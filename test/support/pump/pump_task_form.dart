import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/categories/category.dart';
import 'package:terminasks/domain/notes/book/note_book.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/domain/tasks/chosen_note.dart';
import 'package:terminasks/domain/tasks/task.dart';
import 'package:terminasks/ui/board/form/dialog/task_form_dialog.dart';
import 'package:terminasks/ui/board/form/task_form_changes.dart';
import 'package:terminasks/ui/board/form/task_form_state.dart';

import '../fakes/fake_form_changes.dart';
import '../input/click_on.dart';
import '../look/today_scene.dart';
import 'pump_themed.dart';
import 'task_form_stage.dart';

/// The day of the screens of today's app.
final Day formToday = Day(2026, 12, 24);

/// The form of a new task, as today's app opens it.
TaskFormState newForm() {
  return TaskFormState.blank(
    day: formToday,
    category: todayScene().categories.first,
  );
}

/// The task that today's app has open in the form.
Task essayTask() =>
    todayScene().tasks.singleWhere((task) => task.id == 'essay');

/// The form of [essayTask], as today's app opens it.
TaskFormState essayForm() {
  final task = essayTask();
  final category = todayScene().categories.singleWhere(
    (category) => category.id == task.categoryId,
  );
  return TaskFormState.of(task, category: category);
}

/// The form of the task that today's app has open in the states of the note,
/// which points at one.
TaskFormState notedForm() {
  final task = todayScene().tasks.singleWhere((task) => task.id == 'dinner');
  final category = todayScene().categories.singleWhere(
    (category) => category.id == task.categoryId,
  );
  return TaskFormState.of(
    task,
    category: category,
    note: (id: 'moving', isNew: false),
  );
}

/// [newForm] with [note] chosen.
TaskFormState formWithNote(ChosenNote? note) {
  return newForm().copyWith(note: () => note);
}

/// [newForm] with a note to be created with its task.
TaskFormState creatingForm() => formWithNote((id: 'drawn', isNew: true));

/// A dialog on the screen, and what it asked.
typedef ShownTaskForm = ({
  ValueNotifier<TaskFormState> form,
  List<String> log,
  FocusNode titleFocus,
});

/// Shows the dialog of [form] over the ground of the app, ready to be captured.
///
/// Who saves answers with [outcome]. With [hasTitleFocus], the title has the
/// focus, as when the form opens. The categories and the notes are those of
/// today's app, or [categories] and [book], and [onCreateCategory] answers who
/// creates one.
Future<ShownTaskForm> pumpTaskForm(
  WidgetTester tester, {
  TaskFormState? form,
  TaskFormOutcome outcome = TaskFormOutcome.saved,
  Tone tone = Tone.dark,
  Size physicalSize = const Size(1920, 1080),
  double pixelRatio = 1,
  bool hasTitleFocus = true,
  List<Category>? categories,
  AsyncValue<NoteBook>? book,
  Future<bool> Function(String name)? onCreateCategory,
}) async {
  final shown = (
    form: ValueNotifier(form ?? newForm()),
    log: <String>[],
    titleFocus: FocusNode(),
  );
  addTearDown(shown.form.dispose);
  addTearDown(shown.titleFocus.dispose);
  final changes = FakeFormChanges(
    shown.form,
    shown.log,
    onCreateCategory: onCreateCategory,
  );
  await pumpThemed(
    tester,
    overGround(
      shown.form,
      tone,
      (form) => _dialogOf(
        form,
        shown,
        changes: changes,
        categories: categories ?? todayScene().categories,
        book: book ?? AsyncData(todayScene().book),
        outcome: outcome,
      ),
    ),
    tone: tone,
    physicalSize: physicalSize,
    pixelRatio: pixelRatio,
  );
  if (hasTitleFocus) {
    shown.titleFocus.requestFocus();
    await tester.pumpAndSettle();
  }
  return shown;
}

/// The dialog of [form], which writes down in [shown] what it asks.
Widget _dialogOf(
  TaskFormState form,
  ShownTaskForm shown, {
  required TaskFormChanges changes,
  required List<Category> categories,
  required AsyncValue<NoteBook> book,
  required TaskFormOutcome outcome,
}) {
  return TaskFormDialog(
    form: form,
    changes: changes,
    categories: categories,
    book: book,
    today: formToday,
    titleFocus: shown.titleFocus,
    onSave: () => saveOnStage(shown.form, shown.log, outcome),
    onOpenNote: () => shown.log.add('openNote'),
    onClose: () => shown.log.add('close'),
    onDelete: () => shown.log.add('delete'),
    onSaveOnlyThisDay: () =>
        saveOnStage(shown.form, shown.log, outcome, 'saveOnlyThisDay'),
    onStop: () => shown.log.add('stop'),
  );
}

/// The part of the dialog that today's app calls [name].
Finder formPart(String name) => find.byKey(ValueKey(name));

/// The text that is written in the field [name].
Finder formEditable(String name) {
  return find.descendant(
    of: formPart(name),
    matching: find.byType(EditableText),
  );
}

/// Clicks on the part [name], and waits for what it opens.
Future<void> clickOnForm(WidgetTester tester, String name) async {
  await clickOn(tester, formPart(name));
  await tester.pumpAndSettle();
}

/// Presses [key] in the dialog, and waits for what it does.
Future<void> pressInForm(WidgetTester tester, LogicalKeyboardKey key) async {
  await tester.sendKeyEvent(key);
  await tester.pumpAndSettle();
}

/// What is written in the field [name].
String writtenInForm(WidgetTester tester, String name) {
  return tester.widget<EditableText>(formEditable(name)).controller.text;
}

/// The part of the body that shows, between the lines of the head and the foot.
Rect formBodyRect(WidgetTester tester) {
  return tester.getRect(
    find
        .ancestor(
          of: formPart('descriptionField'),
          matching: find.byType(SingleChildScrollView),
        )
        .last,
  );
}
