import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';

import '../pixels/capture_pixels.dart';
import '../pump/pump_themed.dart';
import 'today_look.dart';

/// Shows [child] where today's app draws it, ready to be compared: in the
/// window of [look], over the ground of the app.
///
/// Its top left corner is the one of [at], moved to the nearest whole pixel, as
/// Chrome paints it. With [fills], the child gets the exact size of [at];
/// without it, the child decides its own. What the child opens over itself is
/// also in the photo.
Future<void> pumpLook(
  WidgetTester tester,
  TodayLook look,
  Widget child, {
  required Rect at,
  required Tone tone,
  bool fills = false,
  bool isMotionReduced = false,
}) {
  return pumpThemed(
    tester,
    RepaintBoundary(
      key: capturedKey,
      child: ColoredBox(
        color: clayPalette(tone).bg,
        child: Overlay.wrap(
          child: Stack(
            children: [
              Positioned(
                left: at.left.roundToDouble(),
                top: at.top.roundToDouble(),
                width: fills ? at.width : null,
                height: fills ? at.height : null,
                child: child,
              ),
            ],
          ),
        ),
      ),
    ),
    tone: tone,
    physicalSize: look.window,
    isMotionReduced: isMotionReduced,
  );
}
