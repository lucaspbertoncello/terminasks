import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/data/categories/categories_repository_provider.dart';
import 'package:terminasks/data/shared/new_id/new_id_provider.dart';
import 'package:terminasks/data/shared/write_queue/write_queue_provider.dart';
import 'package:terminasks/domain/calendar/clock_time.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/categories/category.dart';
import 'package:terminasks/domain/categories/category_name.dart';
import 'package:terminasks/domain/categories/next_category_color.dart';
import 'package:terminasks/domain/shared/write_failure/write_failure.dart';
import 'package:terminasks/domain/tasks/form/block_length.dart';
import 'package:terminasks/domain/tasks/form/day_preset.dart';
import 'package:terminasks/domain/tasks/notice/task_notices.dart';
import 'package:terminasks/domain/tasks/task_draft.dart';
import 'package:terminasks/domain/tasks/task_priority.dart';
import 'package:terminasks/ui/board/actions/task_actions_provider.dart';
import 'package:terminasks/ui/board/categories/categories_provider.dart';
import 'package:terminasks/ui/board/form/task_form_changes.dart';
import 'package:terminasks/ui/board/form/task_form_opening.dart';
import 'package:terminasks/ui/board/form/task_form_state.dart';
import 'package:terminasks/ui/notice/announce_provider.dart';
import 'package:terminasks/ui/notice/toast_provider.dart';
import 'package:terminasks/ui/status_bar/failure_notice.dart';
import 'package:terminasks/ui/status_bar/status_message.dart';
import 'package:terminasks/ui/status_bar/status_message_provider.dart';

/// The form of a task, by its id, or of a new one, by null.
///
/// It is let go when the form closes, and with it what was not saved.
final taskFormProvider = NotifierProvider.autoDispose
    .family<TaskFormNotifier, TaskFormState, String?>(TaskFormNotifier.new);

/// Keeps what is written in the form, saves it and deletes its task.
class TaskFormNotifier extends Notifier<TaskFormState>
    implements TaskFormChanges {
  /// Creates the one of the task [_taskId], or of a new one when it is null.
  TaskFormNotifier(this._taskId);

  final String? _taskId;

  // Closed, the form takes a moment to be let go: it is not on screen by then.
  bool _isOnScreen = true;
  int _heldMinutes = usualBlockMinutes;
  Future<TaskFormOutcome>? _saving;
  Future<bool>? _deleting;

  @override
  TaskFormState build() {
    _isOnScreen = true;
    ref
      ..onCancel(() => _isOnScreen = false)
      ..onResume(() => _isOnScreen = true);
    final opened = openTaskForm(ref, _taskId);
    _heldMinutes = blockMinutes(opened.start, opened.end);
    _saving = null;
    _deleting = null;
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

  void _change(TaskFormState changed) {
    state = changed.copyWith(failure: () => null);
  }

  @override
  Future<bool> createCategory(String name) async {
    final messages = ref.read(statusMessageProvider.notifier);
    final existing = ref.read(categoriesProvider).value ?? const [];
    final problem = categoryNameProblem(name, existing);
    if (problem != null) {
      messages.show(problem.text, kind: StatusMessageKind.failure);
      return false;
    }
    final category = Category(
      id: ref.read(newIdProvider)(),
      name: name,
      color: nextCategoryColor(existing),
    );
    final categories = ref.read(categoriesRepositoryProvider);
    try {
      await ref.read(writeQueueProvider).run(() => categories.add(category));
    } on WriteFailure catch (failure) {
      messages.showFailure(writeFailureText(failure));
      return false;
    }
    if (ref.mounted) {
      setCategory(category);
    }
    return true;
  }

  /// Saves the task as the form says.
  ///
  /// Asked again before it ends, or once the task is saved, it gives the same
  /// answer and saves nothing more: a form makes a single task.
  Future<TaskFormOutcome> save() {
    final saving = _saving;
    if (saving != null) {
      return saving;
    }
    final draft = state.draft;
    if (draft.title.isEmpty) {
      state = state.copyWith(isTitleMissing: true);
      return Future.value(TaskFormOutcome.titleMissing);
    }
    return _saving = _save(draft);
  }

  Future<TaskFormOutcome> _save(TaskDraft draft) async {
    final actions = ref.read(taskActionsProvider);
    final id = _taskId;
    final isSaved = await _isDone(
      id == null ? actions.create(draft) : actions.edit(id, draft),
    );
    if (isSaved) {
      return TaskFormOutcome.saved;
    }
    _saving = null;
    return TaskFormOutcome.refused;
  }

  /// Deletes the task, and says so. Gives false when the database refuses it.
  ///
  /// Asked again before it ends, or once the task is gone, it gives the same
  /// answer and says nothing more.
  Future<bool> delete() => _deleting ??= _delete();

  Future<bool> _delete() async {
    final id = _taskId;
    if (id == null) {
      throw StateError('A new task cannot be deleted.');
    }
    final toasts = ref.read(toastProvider.notifier);
    final isDeleted = await _isDone(ref.read(taskActionsProvider).remove(id));
    if (isDeleted) {
      toasts.show(deletedText);
    } else {
      _deleting = null;
    }
    return isDeleted;
  }

  /// Whether [write] was accepted. A refusal is told in the form or, when it is
  /// closed by then, on the status bar.
  Future<bool> _isDone(Future<WriteFailure?> write) async {
    final messages = ref.read(statusMessageProvider.notifier);
    final failure = await write;
    if (failure == null) {
      return true;
    }
    final why = writeFailureText(failure);
    if (ref.mounted && _isOnScreen) {
      state = state.copyWith(failure: () => why);
      // Here and not where it is drawn: the same refusal twice is told twice.
      ref.read(announceProvider)(why);
    } else {
      messages.showFailure(why);
    }
    return false;
  }
}
