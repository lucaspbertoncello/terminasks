import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/domain/board/board_columns.dart';
import 'package:terminasks/domain/tasks/task.dart';
import 'package:terminasks/domain/tasks/task_status.dart';
import 'package:terminasks/ui/board/card/box_pops_provider.dart';
import 'package:terminasks/ui/board/columns/board_columns.dart';
import 'package:terminasks/ui/board/columns/column_widths.dart';
import 'package:terminasks/ui/board/columns/place_names.dart';
import 'package:terminasks/ui/board/motion/card_flight.dart';
import 'package:terminasks/ui/board/motion/card_flights_provider.dart';
import 'package:terminasks/ui/board/motion/card_landing.dart';
import 'package:terminasks/ui/board/motion/task_trips_provider.dart';
import 'package:terminasks/ui/shared/motion/motion_places.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';

/// The trips of the tasks, as the stage of the board follows them: it takes
/// their cards off, and ends each trip when the card gets there or when it
/// never will.
///
/// It ends them only after what is happening: whoever is telling that the board
/// changed reads the trips, and would not hear that they changed too.
class BoardTrips {
  /// Follows the trips for the stage of [_ref], whose columns are the ones that
  /// [_readColumns] gives.
  BoardTrips(this._ref, this._readColumns)
    : _trips = _ref.read(taskTripsProvider.notifier),
      _flights = _ref.read(cardFlightsProvider.notifier) {
    _ref.listenManual(taskTripsProvider, (_, trips) {
      _rememberCards(trips);
      checkSoon();
    });
    checkSoon();
  }

  final WidgetRef _ref;
  final List<BoardColumn>? Function() _readColumns;
  final TaskTripsNotifier _trips;
  final CardFlightsNotifier _flights;

  // The task that the card of each trip showed when the trip began, by the
  // number of the trip.
  final Map<int, Task?> _before = {};

  /// Takes off the cards of the tasks [ids], from where they are seen to their
  /// places in the next [columns].
  void takeOff(Set<String> ids, List<BoardColumn> columns) {
    final places = MotionPlaces.maybeOf(_ref.context);
    if (places == null || ids.isEmpty) {
      return;
    }
    final isNarrow = _hasNarrowCards(columns.length);
    for (final task in columns.expand((column) => column.tasks)) {
      final id = task.id;
      final from = ids.contains(id)
          ? places.shownOf(placeOfFlight(id)) ?? places.shownOf(placeOfCard(id))
          : null;
      if (from != null) {
        unawaited(_fly(task, isNarrow: isNarrow, from: from));
      }
    }
  }

  /// The cards of the tasks [ids] are not in the columns anymore: their copies
  /// go away.
  void drop(Set<String> ids) => ids.forEach(_flights.drop);

  /// Every card takes its place at once, and the trips are over.
  void dropAll() {
    _flights.dropAll();
    checkSoon();
  }

  /// Ends the trips that are over, once what is happening ends.
  void checkSoon() {
    scheduleMicrotask(() {
      if (_ref.context.mounted) {
        _endTheOnesOver();
      }
    });
  }

  /// The stage leaves the screen: nothing is on its way anymore.
  void dispose() {
    scheduleMicrotask(() {
      _flights.dropAll();
      _trips.endAll();
    });
  }

  Future<void> _fly(
    Task task, {
    required bool isNarrow,
    required Rect from,
  }) async {
    final hasLanded = await _flights.fly(
      task: task,
      isNarrow: isNarrow,
      from: from,
      kind: FlightKind.toColumn,
    );
    if (!hasLanded || !_ref.context.mounted) {
      return;
    }
    if (task.status == TaskStatus.done) {
      _ref.read(boxPopsProvider.notifier).pop(task.id);
    }
    _endTheOnesOver();
  }

  bool _hasNarrowCards(int count) {
    final stage = _ref.context.findRenderObject();
    if (stage is! RenderBox) {
      return false;
    }
    final metrics = TerminalTheme.of(_ref.context).metrics;
    return hasNarrowCards(
      available: BoardColumns.availableIn(stage.size.width, metrics),
      count: count,
    );
  }

  void _rememberCards(Map<String, TaskTrip> trips) {
    final numbers = {for (final trip in trips.values) trip.number};
    _before.removeWhere((number, _) => !numbers.contains(number));
    for (final MapEntry(key: id, value: trip) in trips.entries) {
      _before.putIfAbsent(trip.number, () => _findCard(id));
    }
  }

  Task? _findCard(String id) {
    return (_readColumns() ?? const <BoardColumn>[])
        .expand((column) => column.tasks)
        .where((task) => task.id == id)
        .firstOrNull;
  }

  void _endTheOnesOver() {
    final flying = {
      for (final flight in _ref.read(cardFlightsProvider)) flight.task.id,
    };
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

  /// Whether [card] waits for the write of its [trip]. One that already was in
  /// the column of an earlier action may be the same as before.
  bool _isStillToBeSaved(TaskTrip trip, Task? card) {
    if (card == null) {
      return false;
    }
    final isThere = card.status == trip.after.status;
    final hasChanged = card == trip.after || card != _before[trip.number];
    return !(isThere && hasChanged);
  }
}
