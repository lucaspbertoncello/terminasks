import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/categories/category.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/domain/tasks/task.dart';
import 'package:terminasks/ui/board/form/dialog/task_form_dialog.dart';
import 'package:terminasks/ui/board/form/task_form_changes.dart';
import 'package:terminasks/ui/board/form/task_form_state.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';

import '../fakes/fake_form_changes.dart';
import '../input/click_on.dart';
import '../look/today_scene.dart';
import '../pixels/capture_pixels.dart';
import 'pump_themed.dart';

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

/// A dialog on the screen, and what it asked.
typedef ShownTaskForm = ({
  ValueNotifier<TaskFormState> form,
  List<String> log,
  FocusNode titleFocus,
});

/// Shows the dialog of [form] over the ground of the app, ready to be captured.
///
/// Who saves answers with [outcome]. With [hasTitleFocus], the title has the
/// focus, as when the form opens. The categories are those of today's app, or
/// [categories], and [onCreateCategory] answers who creates one.
Future<ShownTaskForm> pumpTaskForm(
  WidgetTester tester, {
  TaskFormState? form,
  TaskFormOutcome outcome = TaskFormOutcome.saved,
  Tone tone = Tone.dark,
  Size physicalSize = const Size(1920, 1080),
  double pixelRatio = 1,
  bool hasTitleFocus = true,
  List<Category>? categories,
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
    _overGround(
      shown,
      tone,
      (form) => _dialogOf(
        form,
        shown,
        changes: changes,
        categories: categories ?? todayScene().categories,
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
  required TaskFormOutcome outcome,
}) {
  return TaskFormDialog(
    form: form,
    changes: changes,
    categories: categories,
    today: formToday,
    titleFocus: shown.titleFocus,
    onSave: () => _save(shown, outcome),
    onClose: () => shown.log.add('close'),
    onDelete: () => shown.log.add('delete'),
    onSaveOnlyThisDay: () => _save(shown, outcome, 'saveOnlyThisDay'),
    onStop: () => shown.log.add('stop'),
  );
}

/// Saves as the notifier of the form would, with this [outcome], and writes
/// down what was [asked].
Future<TaskFormOutcome> _save(
  ShownTaskForm shown,
  TaskFormOutcome outcome, [
  String asked = 'save',
]) async {
  shown.log.add(asked);
  if (outcome == TaskFormOutcome.titleMissing) {
    shown.form.value = shown.form.value.copyWith(isTitleMissing: true);
  }
  return outcome;
}

/// The [dialog] of what is shown, over the ground of the app.
Widget _overGround(
  ShownTaskForm shown,
  Tone tone,
  Widget Function(TaskFormState form) dialog,
) {
  return RepaintBoundary(
    key: capturedKey,
    child: ColoredBox(
      color: clayPalette(tone).bg,
      // What opens over the dialog is also in the photo.
      child: Overlay.wrap(
        child: ValueListenableBuilder(
          valueListenable: shown.form,
          builder: (_, form, _) => dialog(form),
        ),
      ),
    ),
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
