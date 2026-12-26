import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/domain/board/board_columns.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/tasks/task.dart';
import 'package:terminasks/domain/tasks/task_status.dart';
import 'package:terminasks/ui/board/card/box_pops_provider.dart';
import 'package:terminasks/ui/board/columns/board_columns.dart';
import 'package:terminasks/ui/board/columns/column_widths.dart';
import 'package:terminasks/ui/board/columns/place_names.dart';
import 'package:terminasks/ui/board/motion/card_flight.dart';
import 'package:terminasks/ui/board/motion/card_flights_provider.dart';
import 'package:terminasks/ui/board/motion/task_trips_provider.dart';
import 'package:terminasks/ui/board/motion/trip_sounds.dart';
import 'package:terminasks/ui/board/week/day_pulse_provider.dart';
import 'package:terminasks/ui/board/week/week_places.dart';
import 'package:terminasks/ui/shared/motion/motion_places.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';

/// The copies of the cards that the stage of the board sends over it: to
/// another column, or to another day.
class BoardFlights {
  /// Creates them for the stage of [_ref], where they are heard as [_sounds]. It
  /// tells [_onLanded] the id of each task whose copy got there.
  BoardFlights(this._ref, this._sounds, this._onLanded)
    : _flights = _ref.read(cardFlightsProvider.notifier);

  final WidgetRef _ref;
  final TripSounds _sounds;
  final ValueChanged<String> _onLanded;
  final CardFlightsNotifier _flights;

  /// The ids of the tasks whose copies are in the air.
  Set<String> get inTheAir {
    return {
      for (final flight in _ref.read(cardFlightsProvider)) flight.task.id,
    };
  }

  /// Takes off the cards of the tasks [ids], which were in the columns [from],
  /// from where they are seen to their places in the next ones, [to].
  void takeOff(
    Set<String> ids, {
    required List<BoardColumn> from,
    required List<BoardColumn> to,
  }) {
    for (final task in _tasksOf(ids, to)) {
      final before = taskIn(from, task.id);
      final flight = _fly(
        task,
        isNarrow: _hasNarrowCards(to.length),
        onLanded: () {
          if (task.status == TaskStatus.done) {
            _ref.read(boxPopsProvider.notifier).pop(task.id);
          }
          if (before != null) {
            _sounds.land(before, task);
          }
        },
      );
      // Who sees it land hears it from the flights.
      unawaited(flight);
    }
  }

  /// Takes off the cards of the tasks [ids] as they are in [columns], to the
  /// tabs of the days where their trips take them or, when the week of
  /// [openDay] does not have the day, to the arrow of its side.
  ///
  /// Gives the ids of the ones that took off.
  Set<String> sendAway(
    Set<String> ids,
    List<BoardColumn> columns, {
    required Day openDay,
  }) {
    final trips = _ref.read(taskTripsProvider);
    final flown = <String>{};
    for (final task in _tasksOf(ids, columns)) {
      final day = trips[task.id]?.after.day ?? openDay;
      final flight = _fly(
        task,
        isNarrow: _hasNarrowCards(columns.length),
        target: placeTowards(day, openDay: openDay),
        onLanded: () => _ref.read(dayPulseProvider.notifier).pulse(day),
      );
      if (flight != null) {
        flown.add(task.id);
      }
    }
    return flown;
  }

  /// Takes off the cards of the tasks [ids] as they are in [columns], one after
  /// the other, to where the day [to] is seen when [openDay] is open.
  ///
  /// Gives the end of the flight of each one that took off, by its id.
  Map<String, Future<void>> takeToDay(
    Set<String> ids,
    List<BoardColumn> columns, {
    required Day openDay,
    required Day to,
  }) {
    final step = TerminalTheme.of(_ref.context).motion.flyAwayStep;
    final isNarrow = _hasNarrowCards(columns.length);
    return {
      for (final (index, task) in _tasksOf(ids, columns).indexed)
        task.id: ?_fly(
          task,
          isNarrow: isNarrow,
          target: placeTowards(to, openDay: openDay),
          delay: step * index,
        ),
    };
  }

  /// The copies of the tasks [ids] go away.
  void drop(Set<String> ids) => ids.forEach(_flights.drop);

  /// Every copy goes away.
  void dropAll() => _flights.dropAll();

  Iterable<Task> _tasksOf(Set<String> ids, List<BoardColumn> columns) {
    return columns
        .expand((column) => column.tasks)
        .where((task) => ids.contains(task.id));
  }

  /// Sends a copy of the card of [task] to [target], or to its place in the
  /// next columns. Gives the end of its flight, or null when it did not take
  /// off: nothing leaves from a place that is not known.
  Future<void>? _fly(
    Task task, {
    required bool isNarrow,
    VoidCallback? onLanded,
    String? target,
    Duration delay = Duration.zero,
  }) {
    final places = MotionPlaces.maybeOf(_ref.context);
    final from =
        places?.shownOf(placeOfFlight(task.id)) ??
        places?.shownOf(placeOfCard(task.id));
    if (from == null) {
      return null;
    }
    final landing = _flights.fly(
      task: task,
      isNarrow: isNarrow,
      from: from,
      kind: target == null ? FlightKind.toColumn : FlightKind.toDay,
      target: target,
      delay: delay,
    );
    return _waitFor(landing, task.id, onLanded);
  }

  Future<void> _waitFor(
    Future<bool> landing,
    String id,
    VoidCallback? onLanded,
  ) async {
    if (await landing && _ref.context.mounted) {
      onLanded?.call();
      _onLanded(id);
    }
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
}
