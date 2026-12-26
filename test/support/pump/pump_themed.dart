import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/app_font.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/shared/focus/keyboard_focus_ring.dart';
import 'package:terminasks/ui/shared/keys/app_shortcuts.dart';
import 'package:terminasks/ui/shared/tooltip/escape_through_tooltips.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';
import 'package:terminasks/ui/theme/terminal_theme_data.dart';

/// Gives the screen [physicalSize], with [pixelRatio] physical pixels in each
/// logical one, until the test ends.
void useScreen(
  WidgetTester tester, {
  Size physicalSize = const Size(1920, 1080),
  double pixelRatio = 1,
}) {
  tester.view
    ..physicalSize = physicalSize
    ..devicePixelRatio = pixelRatio;
  addTearDown(tester.view.reset);
}

/// Shows [child] alone on a screen, inside the theme and with the keys of an
/// app (Tab, Enter, Space).
///
/// As in the frame of the window, lists and tooltips open over the [child],
/// Escape goes through the tooltips, and the focus ring follows the keyboard.
///
/// The [child] is given the size of the whole screen. The screen goes back to
/// normal when the test ends. Who asks for a [font] other than Geist Mono loads
/// it first, with `loadAppFonts`.
Future<void> pumpThemed(
  WidgetTester tester,
  Widget child, {
  Tone tone = Tone.dark,
  AppFont font = AppFont.geist,
  Size physicalSize = const Size(1920, 1080),
  double pixelRatio = 1,
  bool isMotionReduced = false,
}) async {
  useScreen(tester, physicalSize: physicalSize, pixelRatio: pixelRatio);

  final theme = TerminalThemeData(
    tone: tone,
    font: font,
    pixelRatio: pixelRatio,
    isMotionReduced: isMotionReduced,
  );
  await tester.pumpWidget(
    WidgetsApp(
      color: theme.colors.bg,
      shortcuts: appShortcuts(),
      // Without a scope that takes the focus, no key reaches the app.
      builder: (_, _) => FocusScope(
        autofocus: true,
        child: TerminalTheme(
          data: theme,
          child: KeyboardFocusRing(
            child: EscapeThroughTooltips(child: Overlay.wrap(child: child)),
          ),
        ),
      ),
    ),
  );
}
