import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/domain/tasks/task.dart';
import 'package:terminasks/ui/board/form/dialog/task_form_dialog.dart';
import 'package:terminasks/ui/board/form/task_form_changes.dart';
import 'package:terminasks/ui/board/form/task_form_state.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';

import '../fakes/fake_form_changes.dart';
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
/// focus, as when the form opens.
Future<ShownTaskForm> pumpTaskForm(
  WidgetTester tester, {
  TaskFormState? form,
  TaskFormOutcome outcome = TaskFormOutcome.saved,
  Tone tone = Tone.dark,
  Size physicalSize = const Size(1920, 1080),
  double pixelRatio = 1,
  bool hasTitleFocus = true,
}) async {
  final shown = (
    form: ValueNotifier(form ?? newForm()),
    log: <String>[],
    titleFocus: FocusNode(),
  );
  addTearDown(shown.form.dispose);
  addTearDown(shown.titleFocus.dispose);
  final changes = FakeFormChanges(shown.form, shown.log);
  Future<TaskFormOutcome> save() async {
    shown.log.add('save');
    if (outcome == TaskFormOutcome.titleMissing) {
      shown.form.value = shown.form.value.copyWith(isTitleMissing: true);
    }
    return outcome;
  }

  await pumpThemed(
    tester,
    _overGround(shown, changes, save, tone),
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

/// The dialog over the ground of the app.
Widget _overGround(
  ShownTaskForm shown,
  TaskFormChanges changes,
  Future<TaskFormOutcome> Function() save,
  Tone tone,
) {
  return RepaintBoundary(
    key: capturedKey,
    child: ColoredBox(
      color: clayPalette(tone).bg,
      child: ValueListenableBuilder(
        valueListenable: shown.form,
        builder: (_, form, _) => TaskFormDialog(
          form: form,
          changes: changes,
          categories: todayScene().categories,
          today: formToday,
          titleFocus: shown.titleFocus,
          onSave: save,
          onClose: () => shown.log.add('close'),
          onDelete: () => shown.log.add('delete'),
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
