import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';

import '../pixels/capture_pixels.dart';
import 'pump_themed.dart';

/// Where [pumpAgendaItem] puts the top left corner of what it shows.
const Offset itemCorner = Offset(40, 40);

/// Shows [child] alone, [size] big, over the ground of the app, ready to be
/// captured.
Future<void> pumpAgendaItem(
  WidgetTester tester,
  Widget child, {
  Size size = const Size(300, 85),
  Tone tone = Tone.dark,
  double pixelRatio = 1,
  bool isMotionReduced = false,
}) {
  return pumpThemed(
    tester,
    RepaintBoundary(
      key: capturedKey,
      child: ColoredBox(
        color: clayPalette(tone).bg,
        child: Stack(
          children: [
            Positioned(
              left: itemCorner.dx,
              top: itemCorner.dy,
              width: size.width,
              height: size.height,
              child: child,
            ),
          ],
        ),
      ),
    ),
    tone: tone,
    pixelRatio: pixelRatio,
    isMotionReduced: isMotionReduced,
  );
}
