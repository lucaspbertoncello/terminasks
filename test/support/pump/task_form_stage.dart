import 'package:flutter/widgets.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/board/form/task_form_changes.dart';
import 'package:terminasks/ui/board/form/task_form_state.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';

import '../pixels/capture_pixels.dart';

/// Saves as the notifier of the form would, with this [outcome], and writes
/// down in [log] what was [asked].
Future<TaskFormOutcome> saveOnStage(
  ValueNotifier<TaskFormState> form,
  List<String> log,
  TaskFormOutcome outcome, [
  String asked = 'save',
]) async {
  log.add(asked);
  if (outcome == TaskFormOutcome.titleMissing) {
    form.value = form.value.copyWith(isTitleMissing: true);
  }
  return outcome;
}

/// The [dialog] of what [form] has, over the ground of the app, ready to be
/// captured.
Widget overGround(
  ValueNotifier<TaskFormState> form,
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
          valueListenable: form,
          builder: (_, state, _) => dialog(state),
        ),
      ),
    ),
  );
}
