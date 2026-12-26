import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/data/routines/routines_repository_provider.dart';
import 'package:terminasks/data/tasks/tasks_repository_provider.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/routines/change/routine_change.dart';
import 'package:terminasks/domain/routines/change/stop_routine.dart';
import 'package:terminasks/domain/routines/list/whole_routine_task.dart';
import 'package:terminasks/domain/routines/notice/routine_notices.dart';
import 'package:terminasks/domain/routines/routine_part.dart';
import 'package:terminasks/domain/routines/weekdays.dart';
import 'package:terminasks/domain/shared/write_failure/write_failure.dart';
import 'package:terminasks/domain/shared/write_failure/write_failure_text.dart';
import 'package:terminasks/domain/tasks/task.dart';
import 'package:terminasks/domain/tasks/task_draft.dart';
import 'package:terminasks/domain/tasks/task_priority.dart';
import 'package:terminasks/ui/board/actions/draft_note.dart';
import 'package:terminasks/ui/board/actions/routine_saver.dart';
import 'package:terminasks/ui/board/day/open_day_provider.dart';
import 'package:terminasks/ui/board/day/today_provider.dart';
import 'package:terminasks/ui/sound/app_sound.dart';
import 'package:terminasks/ui/status_bar/failure_notice.dart';
import 'package:terminasks/ui/status_bar/status_message_provider.dart';

/// A routine as the writes before left it, on `today`: its `parts`, the task
/// `open` of the day from which on it changes, and the priority the list
/// `shown`, which is the one of the part, not of that task.
typedef _WholeRoutine = ({
  Task open,
  List<RoutinePart> parts,
  Day today,
  TaskPriority shown,
});

/// Changes and stops a routine as a whole, whatever became of its day of today.
///
/// `RoutineActions` tells what each action does.
class WholeRoutineActions {
  /// Creates the actions over the providers of the app.
  const WholeRoutineActions(this._ref);

  static const List<AppSound> _deleted = [AppSound.delete];

  final Ref _ref;

  RoutineSaver get _saver => RoutineSaver(_ref);

  /// Does `RoutineActions.saveWhole`.
  Future<WriteFailure?> save(
    String routineId,
    TaskDraft draft,
    Weekdays? weekdays,
  ) {
    return _change(routineId, (whole) async {
      final (:open, :parts, :today, :shown) = whole;
      // The day may have turned since the form opened.
      final asked = await withNoteThatIsThere(_ref, draft.onDay(open.day));
      return _saver.change(
        open,
        asked,
        weekdays,
        parts: parts,
        today: today,
        before: shown,
      );
    });
  }

  /// Does `RoutineActions.stopWhole`.
  Future<WriteFailure?> stop(String routineId) {
    return _change(
      routineId,
      (whole) => _saver.apply(_stopOf(whole), sounds: _deleted),
    );
  }

  /// Does `RoutineActions.stopFromList`.
  Future<bool> stopFromList(String routineId) async {
    final failure = await _change(routineId, (whole) {
      final stop = (change: _stopOf(whole).change, notice: stoppedFromListText);
      return _saver.apply(stop, sounds: _deleted, barTime: wholeRoutineNotice);
    });
    if (failure != null && _ref.mounted) {
      _ref
          .read(statusMessageProvider.notifier)
          .showFailure(writeFailureText(failure));
    }
    return failure == null;
  }

  RoutineSave _stopOf(_WholeRoutine whole) {
    return stopRoutine(whole.open, parts: whole.parts, today: whole.today);
  }

  /// Saves by [change], given the routine [routineId] as it is. When it is over
  /// or gone, nothing is saved, told or heard.
  Future<WriteFailure?> _change(
    String routineId,
    Future<RoutineNews> Function(_WholeRoutine whole) change,
  ) {
    // The day the person acted on: another one may open before the write ends.
    final openDay = _ref.read(openDayProvider);
    return _saver.saveAndTell(() async {
      final whole = await _read(routineId);
      return whole == null ? null : change(whole);
    }, openDay: openDay);
  }

  Future<_WholeRoutine?> _read(String routineId) async {
    final today = _ref.read(todayProvider);
    final tasks = _ref.read(tasksRepositoryProvider);
    final parts = await _ref
        .read(routinesRepositoryProvider)
        .partsOf(routineId);
    final asked = wholeRoutineTask(parts, routineId, today: today);
    if (asked == null) {
      return null;
    }
    final dayTasks = await tasks.ofDay(asked.day);
    // The one that the day has may be done, and may have the id of the ordinary
    // task it was. There is none when it was deleted from the day, and when the
    // routine does not fall on it.
    final saved = dayTasks
        .where((task) => task.routineId == routineId)
        .firstOrNull;
    return (
      open: saved ?? asked,
      parts: parts,
      today: today,
      shown: asked.priority,
    );
  }
}
