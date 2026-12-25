import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/domain/calendar/clock_time.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/categories/category.dart';
import 'package:terminasks/domain/routines/notice/routine_notices.dart';
import 'package:terminasks/domain/routines/repetition.dart';
import 'package:terminasks/domain/tasks/form/block_length.dart';
import 'package:terminasks/domain/tasks/form/day_preset.dart';
import 'package:terminasks/domain/tasks/notice/task_notices.dart';
import 'package:terminasks/domain/tasks/task_priority.dart';
import 'package:terminasks/ui/board/categories/category_actions_provider.dart';
import 'package:terminasks/ui/board/form/task_form_changes.dart';
import 'package:terminasks/ui/board/form/task_form_opening.dart';
import 'package:terminasks/ui/board/form/task_form_requests.dart';
import 'package:terminasks/ui/board/form/task_form_state.dart';
import 'package:terminasks/ui/board/form/task_form_writes.dart';
import 'package:terminasks/ui/notice/announce_provider.dart';
import 'package:terminasks/ui/status_bar/failure_notice.dart';
import 'package:terminasks/ui/status_bar/status_message.dart';
import 'package:terminasks/ui/status_bar/status_message_provider.dart';

/// The form of a task, by its id, or of a new one, by null.
///
/// It is let go when the form closes, and with it what was not saved.
final taskFormProvider = NotifierProvider.autoDispose
    .family<TaskFormNotifier, TaskFormState, String?>(TaskFormNotifier.new);

/// Keeps what is written in the form, and saves, deletes and stops what it is of.
class TaskFormNotifier extends Notifier<TaskFormState>
    implements TaskFormChanges {
  /// Creates the one of the task [_taskId], or of a new one when it is null.
  TaskFormNotifier(this._taskId);

  final String? _taskId;

  // Closed, the form takes a moment to be let go: it is not on screen by then.
  bool _isOnScreen = true;
  int _heldMinutes = usualBlockMinutes;

  // The form of a new task is always this one, built again: what was asked in
  // an opening says nothing in the next.
  int _opening = 0;
  final TaskFormRequests _requests = TaskFormRequests();

  @override
  TaskFormState build() {
    _isOnScreen = true;
    _opening++;
    _requests.clear();
    ref
      ..onCancel(() => _isOnScreen = false)
      ..onResume(() => _isOnScreen = true);
    final opened = openTaskForm(ref, _taskId);
    _heldMinutes = blockMinutes(opened.start, opened.end);
    return opened;
  }

  @override
  void setTitle(String text) {
    _change(state.copyWith(title: text, isTitleMissing: false));
  }

  @override
  void setDescription(String text) =>
      _change(state.copyWith(description: text));

  @override
  void setDay(Day day) => _change(state.copyWith(day: day));

  @override
  void setStart(ClockTime time) {
    final end = carriedEnd(time, minutes: _heldMinutes);
    _change(state.copyWith(start: () => time, end: end));
  }

  @override
  void setEnd(ClockTime time) => _change(state.copyWith(end: time));

  @override
  void holdBlock() => _heldMinutes = blockMinutes(state.start, state.end);

  @override
  void choosePreset(DayPreset preset) {
    _change(state.copyWith(start: () => preset.start, end: preset.end));
  }

  @override
  void setPriority(TaskPriority priority) {
    _change(state.copyWith(priority: priority));
  }

  @override
  void setCategory(Category? category) {
    _change(state.copyWith(category: () => category));
  }

  @override
  void chooseRepetition(RepetitionKind kind) {
    final TaskFormState(:repetition, :day) = state;
    final chosen = repetition.choosing(kind, weekday: day.weekday);
    _change(state.copyWith(repetition: chosen));
  }

  @override
  void toggleWeekday(int weekday) {
    _change(state.copyWith(repetition: state.repetition.toggled(weekday)));
  }

  void _change(TaskFormState changed) {
    state = changed.copyWith(failure: () => null);
  }

  @override
  Future<bool> createCategory(String name) async {
    final opening = _opening;
    final category = await ref.read(categoryActionsProvider).create(name);
    if (category != null && ref.mounted && opening == _opening) {
      setCategory(category);
    }
    return category != null;
  }

  /// Saves what the form says: the task or, when it repeats, the routine.
  ///
  /// The four things that a form asks do not go together. With one under way or
  /// done, the same one gives the same answer, and another does nothing.
  Future<TaskFormOutcome> save() => _save(TaskFormRequest.save);

  /// Saves what the form says, but for the repetition, on the day of its routine
  /// alone.
  Future<TaskFormOutcome> saveOnlyThisDay() {
    return _save(TaskFormRequest.saveOnlyThisDay);
  }

  /// Deletes the task, the one of a routine only from its day, and says so.
  /// Gives false when it was not deleted.
  Future<bool> delete() => _ask(TaskFormRequest.delete);

  /// Stops the routine of the task. Gives false when it was not stopped.
  Future<bool> stopRepeating() => _ask(TaskFormRequest.stopRepeating);

  Future<TaskFormOutcome> _save(TaskFormRequest request) {
    final missing = _requests.isFree ? _tellMissing(request) : null;
    if (missing != null) {
      return Future.value(missing);
    }
    return _requests.ask(
      request,
      () async => await _isDone(request)
          ? TaskFormOutcome.saved
          : TaskFormOutcome.refused,
      turnedDown: TaskFormOutcome.refused,
    );
  }

  Future<bool> _ask(TaskFormRequest request) {
    return _requests.ask(request, () => _isDone(request), turnedDown: false);
  }

  /// Tells the person what is missing for [request], and gives it; null when
  /// nothing is.
  TaskFormOutcome? _tellMissing(TaskFormRequest request) {
    if (state.draft.title.isEmpty) {
      state = state.copyWith(isTitleMissing: true);
      return TaskFormOutcome.titleMissing;
    }
    if (request == TaskFormRequest.save && state.repetition.isMissingDays) {
      ref
          .read(statusMessageProvider.notifier)
          .show(missingDaysText, kind: StatusMessageKind.failure);
      return TaskFormOutcome.daysMissing;
    }
    return null;
  }

  /// Whether the database did what [request] asks. A refusal is told in the form
  /// or, when it is closed by then, on the status bar.
  Future<bool> _isDone(TaskFormRequest request) async {
    final opening = _opening;
    final messages = ref.read(statusMessageProvider.notifier);
    final failure = await writeTaskForm(ref, request, state);
    if (failure == null) {
      return true;
    }
    final why = writeFailureText(failure);
    final isSameOpening = opening == _opening;
    if (isSameOpening) {
      _requests.clear();
    }
    if (isSameOpening && ref.mounted && _isOnScreen) {
      state = state.copyWith(failure: () => why);
      // Here and not where it is drawn: the same refusal twice is told twice.
      ref.read(announceProvider)(why);
    } else {
      messages.showFailure(why);
    }
    return false;
  }
}
