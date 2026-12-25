import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/domain/board/board_columns.dart';
import 'package:terminasks/domain/tasks/task.dart';
import 'package:terminasks/ui/board/motion/board_flights.dart';
import 'package:terminasks/ui/board/motion/card_landing.dart';
import 'package:terminasks/ui/board/motion/task_trips_provider.dart';

/// The trips of the tasks, as the stage of the board follows them: it ends each
/// one when the card gets there or when it never will.
///
/// It ends them only after what is happening: whoever is telling that the board
/// changed reads the trips, and would not hear that they changed too.
class BoardTrips {
  /// Follows the trips for the stage of [_ref], whose cards fly as [_flights]
  /// and whose columns are the ones that [_readColumns] gives.
  BoardTrips(this._ref, this._flights, this._readColumns)
    : _trips = _ref.read(taskTripsProvider.notifier) {
    _ref.listenManual(taskTripsProvider, (last, trips) {
      _rememberCards(last ?? const {}, trips);
      checkSoon();
    });
    checkSoon();
  }

  final WidgetRef _ref;
  final BoardFlights _flights;
  final List<BoardColumn>? Function() _readColumns;
  final TaskTripsNotifier _trips;

  // What the card of each trip may still show before the trip is saved, by the
  // number of the trip.
  Map<int, Set<Task?>> _old = const {};

  /// Ends the trips that are over, once what is happening ends.
  void checkSoon() {
    scheduleMicrotask(() {
      if (_ref.context.mounted) {
        check();
      }
    });
  }

  /// Ends the trips that are over. Nobody may be telling that the board
  /// changed.
  void check() {
    final flying = _flights.inTheAir;
    final landing = CardLanding(_ref);
    for (final MapEntry(key: id, value: trip)
        in _ref.read(taskTripsProvider).entries) {
      final card = _findCard(id);
      if (flying.contains(id) || _isStillToBeSaved(trip, card)) {
        continue;
      }
      _trips.end(id, trip.number);
      if (card == null) {
        landing.miss(trip.after);
      } else {
        landing.arrive(card);
      }
    }
  }

  /// The stage leaves the screen: nothing is on its way anymore.
  void dispose() {
    scheduleMicrotask(() {
      _flights.dropAll();
      _trips.endAll();
    });
  }

  void _rememberCards(Map<String, TaskTrip> last, Map<String, TaskTrip> trips) {
    _old = {
      for (final MapEntry(key: id, value: trip) in trips.entries)
        trip.number: _old[trip.number] ?? _oldOf(id, trip, last[id]),
    };
  }

  /// The task [id] as it was when its [trip] began, on the screen and in the
  /// database, and all that it was in the trip [before] this one, whose write
  /// may be seen only now.
  Set<Task?> _oldOf(String id, TaskTrip trip, TaskTrip? before) {
    return {
      _findCard(id),
      trip.before,
      if (before != null) ...[before.after, ...?_old[before.number]],
    };
  }

  Task? _findCard(String id) {
    return (_readColumns() ?? const <BoardColumn>[])
        .expand((column) => column.tasks)
        .where((task) => task.id == id)
        .firstOrNull;
  }

  /// Whether [card] waits for the write of its [trip]. Once it shows something
  /// new, the trip was saved, wherever a later write took the task.
  bool _isStillToBeSaved(TaskTrip trip, Task? card) {
    final old = _old[trip.number] ?? const {};
    return card != null && card != trip.after && old.contains(card);
  }
}
