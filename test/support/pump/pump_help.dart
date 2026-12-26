import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/help/help_panel.dart';

import 'pump_panel.dart';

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
  return pumpPanel(
    tester,
    const HelpPanel(),
    tone: tone,
    physicalSize: physicalSize,
    pixelRatio: pixelRatio,
  );
}
