import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';
import 'package:terminasks/ui/theme/terminal_theme_data.dart';

/// Shows [child] alone on a screen, inside the theme and with the keys of an
/// app (Tab, Enter, Space).
///
/// The [child] is given the size of the whole screen. The screen goes back to
/// normal when the test ends.
Future<void> pumpThemed(
  WidgetTester tester,
  Widget child, {
  Tone tone = Tone.dark,
  Size physicalSize = const Size(1920, 1080),
  double pixelRatio = 1,
  bool isMotionReduced = false,
}) async {
  tester.view
    ..physicalSize = physicalSize
    ..devicePixelRatio = pixelRatio;
  addTearDown(tester.view.reset);

  final theme = TerminalThemeData(
    tone: tone,
    pixelRatio: pixelRatio,
    isMotionReduced: isMotionReduced,
  );
  await tester.pumpWidget(
    WidgetsApp(
      color: theme.colors.bg,
      // Without a scope that takes the focus, no key reaches the app.
      builder: (_, _) => FocusScope(
        autofocus: true,
        child: TerminalTheme(data: theme, child: child),
      ),
    ),
  );
}
