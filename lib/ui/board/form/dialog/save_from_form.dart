import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/board/form/task_form_changes.dart';
import 'package:terminasks/ui/board/layer/layer_focus.dart';

/// Saves with [save] and, when the title is missing, takes the focus to
/// [title], unless the form left the screen.
Future<void> saveFromForm(
  Future<TaskFormOutcome> Function() save,
  FocusNode title,
) async {
  if (await save() == TaskFormOutcome.titleMissing) {
    giveFocus(title);
  }
}
