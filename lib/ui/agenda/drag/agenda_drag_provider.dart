import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/domain/agenda/agenda_week.dart';
import 'package:terminasks/domain/agenda/day_span.dart';
import 'package:terminasks/domain/calendar/clock_time.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/tasks/task.dart';
import 'package:terminasks/domain/tasks/task_times.dart';
import 'package:terminasks/ui/agenda/agenda_provider.dart';
import 'package:terminasks/ui/agenda/drag/agenda_drag.dart';
import 'package:terminasks/ui/board/actions/task_actions_provider.dart';
import 'package:terminasks/ui/board/actions/task_change.dart';
import 'package:terminasks/ui/board/day/open_day_provider.dart';
import 'package:terminasks/ui/sound/app_sound.dart';
import 'package:terminasks/ui/sound/play_sound_provider.dart';

/// The block of the agenda that is being moved or stretched, or null when none
/// is.
final NotifierProvider<AgendaDragNotifier, AgendaDrag?> agendaDragProvider =
    NotifierProvider(AgendaDragNotifier.new);

/// Follows a block from when it is taken until the agenda has it where it was
/// left.
///
/// A drag ends at once when nothing is to be saved, and otherwise when what was
/// saved arrives: until then the agenda holds the week that it shows. Another
/// week that opens ends it too.
class AgendaDragNotifier extends Notifier<AgendaDrag?> {
  Day? _origin;
  bool _isDropped = false;

  // Whether the mouse did not move since it took the block.
  bool _isJustTaken = false;
  ProviderSubscription<Day>? _openWeek;

  // Ends when there is no more use in waiting for what the drag saved. Each drag
  // has its own.
  Completer<void> _end = Completer<void>();

  @override
  AgendaDrag? build() => null;

  /// Takes the block of [task], which is on [day] over the hours [from], to be
  /// moved, or stretched when it [isStretching].
  void start(
    Task task, {
    required DaySpan from,
    required Day day,
    required bool isStretching,
  }) {
    if (state != null) {
      return;
    }
    _origin = day;
    _isDropped = false;
    _isJustTaken = true;
    _end = Completer<void>();
    _openWeek = ref.listen(
      openDayProvider.select((day) => day.weekStart),
      (_, _) => forget(),
    );
    state = (
      task: task,
      from: from,
      day: day,
      times: TaskTimes(
        ClockTime.ofMinute(from.start),
        ClockTime.ofMinute(from.end),
      ),
      isStretching: isStretching,
    );
    _play(AppSound.pickUp);
  }

  /// The block would be left on [day], at [times]. Each jump is heard, but for
  /// the one of the very movement that took it.
  void aimAt(Day day, TaskTimes times) {
    final drag = state;
    final isFirst = _isJustTaken;
    _isJustTaken = false;
    if (drag == null || _isDropped || (drag.day, drag.times) == (day, times)) {
      return;
    }
    state = (
      task: drag.task,
      from: drag.from,
      day: day,
      times: times,
      isStretching: drag.isStretching,
    );
    if (!isFirst) {
      _play(AppSound.tick);
    }
  }

  /// Leaves the block where it is, which is heard before the database answers,
  /// and saves that when it is another place.
  Future<void> drop() async {
    final drag = state;
    if (drag == null || _isDropped) {
      return;
    }
    _isDropped = true;
    _play(AppSound.drop);
    final end = _end;
    try {
      if (!_isAtOrigin(drag)) {
        await _save(drag, end);
      }
    } finally {
      // The drag may be over already, and another one under way.
      if (!end.isCompleted) {
        forget();
      }
    }
  }

  /// The block goes back to where it came from, unless it was dropped.
  void cancel() {
    if (state != null && !_isDropped) {
      _play(AppSound.drop);
      forget();
    }
  }

  /// Ends the drag at once and in silence, wherever it is: the agenda leaves the
  /// screen, or shows another week. What was asked to be saved still is.
  void forget() {
    if (!ref.mounted || state == null) {
      return;
    }
    _openWeek?.close();
    _end.complete();
    state = null;
  }

  void _play(AppSound sound) => ref.read(playSoundProvider)(sound);

  bool _isAtOrigin(AgendaDrag drag) {
    return drag.day == _origin && spanOfTimes(drag.times) == drag.from;
  }

  Future<void> _save(AgendaDrag drag, Completer<void> end) async {
    final change = await ref
        .read(taskActionsProvider)
        .reschedule(drag.task.id, day: drag.day, times: drag.times);
    if (change != null && ref.mounted && !end.isCompleted) {
      await _arrival(change, drag.task, end);
    }
  }

  /// Ends with [end], or when what there is to show is not the task as it was:
  /// neither as the agenda had it, [held], nor as [change] found it in the
  /// database.
  Future<void> _arrival(
    TaskChange change,
    Task held,
    Completer<void> end,
  ) async {
    final old = {held, change.before}..remove(change.after);
    final arrived = Completer<void>();
    final following = ref.listen(agendaProvider, (_, agenda) {
      final isStillOld = switch (agenda) {
        AsyncData(value: final AgendaWeek week) => old.contains(
          week.taskOf(held.id),
        ),
        AsyncError() => false,
        AsyncLoading() => true,
      };
      if (!isStillOld && !arrived.isCompleted) {
        arrived.complete();
      }
    }, fireImmediately: true);
    await Future.any([arrived.future, end.future]);
    following.close();
  }
}
