import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';

import '../pixels/capture_pixels.dart';
import 'pump_themed.dart';

/// Shows [panel] over the ground of the app, in the whole window, ready to be
/// captured.
Future<void> pumpPanel(
  WidgetTester tester,
  Widget panel, {
  Tone tone = Tone.dark,
  Size physicalSize = const Size(1920, 1080),
  double pixelRatio = 1,
}) {
  return pumpThemed(
    tester,
    RepaintBoundary(
      key: capturedKey,
      child: ColoredBox(color: clayPalette(tone).bg, child: panel),
    ),
    tone: tone,
    physicalSize: physicalSize,
    pixelRatio: pixelRatio,
  );
}
