import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/notice/toast_provider.dart';
import 'package:terminasks/ui/notice/toast_stack.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';

import '../pixels/capture_pixels.dart';
import 'pump_themed.dart';

/// The boxes of the toasts on the screen.
final Finder shownToasts = find.byKey(const ValueKey('toast'));

/// The box of the toast that says [text].
Finder toastOf(String text) {
  return find.ancestor(of: find.text(text), matching: shownToasts);
}

/// Shows [toasts] over the ground of the app, which counts its presses in
/// [onGround], ready to be captured. Another call changes what is there.
Future<void> pumpToasts(
  WidgetTester tester,
  List<Toast> toasts, {
  Tone tone = Tone.dark,
  double pixelRatio = 1,
  Size physicalSize = const Size(1920, 1080),
  bool isMotionReduced = false,
  VoidCallback? onGround,
}) {
  return pumpThemed(
    tester,
    RepaintBoundary(
      key: capturedKey,
      child: ColoredBox(
        color: clayPalette(tone).bg,
        child: Stack(
          fit: StackFit.expand,
          children: [
            GestureDetector(behavior: HitTestBehavior.opaque, onTap: onGround),
            ToastStack(toasts: toasts),
          ],
        ),
      ),
    ),
    tone: tone,
    pixelRatio: pixelRatio,
    physicalSize: physicalSize,
    isMotionReduced: isMotionReduced,
  );
}
