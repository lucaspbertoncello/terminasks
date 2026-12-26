import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/domain/categories/category.dart';
import 'package:terminasks/domain/notes/book/note_choices.dart';
import 'package:terminasks/domain/routines/list/whole_routine_task.dart';
import 'package:terminasks/domain/routines/part_of.dart';
import 'package:terminasks/domain/routines/repetition.dart';
import 'package:terminasks/domain/routines/routine_part.dart';
import 'package:terminasks/domain/routines/weekdays.dart';
import 'package:terminasks/domain/tasks/chosen_note.dart';
import 'package:terminasks/domain/tasks/task.dart';
import 'package:terminasks/ui/board/categories/categories_provider.dart';
import 'package:terminasks/ui/board/day/open_day_provider.dart';
import 'package:terminasks/ui/board/day/today_provider.dart';
import 'package:terminasks/ui/board/form/task_form_state.dart';
import 'package:terminasks/ui/board/layer/task_form_target.dart';
import 'package:terminasks/ui/board/routines/routine_parts_provider.dart';
import 'package:terminasks/ui/board/tasks/task_at_hand.dart';
import 'package:terminasks/ui/notes/state/note_book_provider.dart';

/// The form of [target], as it opens over the view on screen.
///
/// It reads the board only once: nothing that changes behind the form touches
/// what the person writes. Throws a [StateError] when the task is neither in
/// the open week nor in the one of today, when the routine is over, and when
/// what it is of repeats and the parts of the routines did not come yet.
TaskFormState openTaskForm(Ref ref, TaskFormTarget target) {
  return switch (target) {
    NewTaskTarget(:final isRepeated) => TaskFormState.blank(
      day: ref.read(openDayProvider),
      category: _categoriesOf(ref).firstOrNull,
      repetition: isRepeated ? Repetition.of(Weekdays.everyDay) : null,
    ),
    TaskTarget(:final id) => _formOf(ref, _taskOf(ref, id)),
    RoutineTarget(:final routineId) => _formOf(
      ref,
      _wholeOf(ref, routineId),
      isWholeRoutine: true,
    ),
  };
}

TaskFormState _formOf(Ref ref, Task task, {bool isWholeRoutine = false}) {
  // One that a list already read does not have counts as none. Without the
  // list, the form cannot tell, and keeps what the task has.
  final categories = ref.read(categoriesProvider).value;
  return TaskFormState.of(
    task,
    category: categories
        ?.where((category) => category.id == task.categoryId)
        .firstOrNull,
    unreadCategoryId: categories == null ? task.categoryId : null,
    note: _noteOf(ref, task),
    repetition: _repetitionOf(ref, task),
    isWholeRoutine: isWholeRoutine,
  );
}

/// The note of [task], as the form keeps it: null when a book already read
/// does not have it.
ChosenNote? _noteOf(Ref ref, Task task) {
  final id = task.noteId;
  if (id == null) {
    return null;
  }
  final note = (id: id, isNew: false);
  // A failure comes without a book.
  final book = ref.read(noteBookProvider).value;
  return book == null ? note : noteIn(book, note);
}

Task _taskOf(Ref ref, String id) {
  return taskAtHand(ref, id) ??
      (throw StateError('The task $id is not in the open week nor in today.'));
}

Task _wholeOf(Ref ref, String routineId) {
  final today = ref.read(todayProvider);
  return wholeRoutineTask(_partsOf(ref), routineId, today: today) ??
      (throw StateError('The routine $routineId is over.'));
}

/// How the routine of [task] repeats on its day; null when [task] is an ordinary
/// one, or when the routine has no part left.
Repetition? _repetitionOf(Ref ref, Task task) {
  final routineId = task.routineId;
  if (routineId == null) {
    return null;
  }
  final part = partOf(_partsOf(ref), routineId, task.day);
  return part == null ? null : Repetition.of(part.content.weekdays);
}

List<RoutinePart> _partsOf(Ref ref) {
  return ref.read(routinePartsProvider).value ??
      (throw StateError('The parts of the routines did not come yet.'));
}

List<Category> _categoriesOf(Ref ref) {
  return ref.read(categoriesProvider).value ?? const [];
}
