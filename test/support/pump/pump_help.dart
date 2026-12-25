import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/help/help_panel.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';

import '../pixels/capture_pixels.dart';
import 'pump_themed.dart';

/// The part of the help with the key [name]; without it, its box.
Finder helpPart([String name = 'help']) => find.byKey(ValueKey(name));

/// Shows the help over the ground of the app, in the whole window, ready to be
/// captured.
Future<void> pumpHelp(
  WidgetTester tester, {
  Tone tone = Tone.dark,
  Size physicalSize = const Size(1920, 1080),
  double pixelRatio = 1,
}) {
  return pumpThemed(
    tester,
    RepaintBoundary(
      key: capturedKey,
      child: ColoredBox(color: clayPalette(tone).bg, child: const HelpPanel()),
    ),
    tone: tone,
    physicalSize: physicalSize,
    pixelRatio: pixelRatio,
  );
}
