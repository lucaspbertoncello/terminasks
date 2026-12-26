import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/app_font.dart';
import 'package:terminasks/ui/theme/terminal_typography.dart';

import '../pixels/capture_pixels.dart';
import '../pump/pump_themed.dart';

/// The size of the screen in which [pumpTitle] shows a title.
const Size titleScreen = Size(320, 240);

/// The color of the screen behind the title.
const Color titleGround = Color(0xFFFFFFFF);

/// The title of a card, in black.
final TextStyle blackTitle = TerminalTypography(font: AppFont.geist).title
    .copyWith(color: const Color(0xFF000000));

/// Shows [title] in the corner of a white screen, [width] wide, ready to be
/// captured.
Future<void> pumpTitle(
  WidgetTester tester,
  Widget title, {
  required double width,
  TextScaler scaler = TextScaler.noScaling,
  double pixelRatio = 1,
}) {
  return pumpThemed(
    tester,
    RepaintBoundary(
      key: capturedKey,
      child: ColoredBox(
        color: titleGround,
        child: MediaQuery(
          data: MediaQueryData(textScaler: scaler),
          child: Align(
            alignment: Alignment.topLeft,
            child: SizedBox(width: width, child: title),
          ),
        ),
      ),
    ),
    physicalSize: titleScreen * pixelRatio,
    pixelRatio: pixelRatio,
  );
}
