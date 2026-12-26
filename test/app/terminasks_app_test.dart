import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/app_font.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/font/font_provider.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';
import 'package:terminasks/ui/theme/terminal_theme_data.dart';
import 'package:terminasks/ui/tone/tone_provider.dart';

import '../support/motion/reduce_motion.dart';
import '../support/pump/pump_shell.dart';

const Widget _home = SizedBox();

void main() {
  testWidgets('the app is titled terminasks', (tester) async {
    await pumpShell(tester, home: _home);

    final app = tester.widget<WidgetsApp>(find.byType(WidgetsApp));
    expect(app.title, 'terminasks');
  });

  testWidgets('the home takes the whole window', (tester) async {
    await pumpShell(tester, home: _home, pixelRatio: 1.25);

    expect(tester.getSize(find.byWidget(_home)), const Size(1536, 864));
  });

  testWidgets('the theme has the scale of the screen and follows the tone', (
    tester,
  ) async {
    await pumpShell(tester, home: _home, tone: Tone.light, pixelRatio: 1.25);
    expect(_themeOfHome(tester), _theme(Tone.light, pixelRatio: 1.25));

    await tester.container().read(toneProvider.notifier).toggle();
    await tester.pump();

    expect(_themeOfHome(tester), _theme(Tone.dark, pixelRatio: 1.25));
    await tester.pump(const Duration(seconds: 2));
  });

  testWidgets('the theme follows the font, and nothing moves in the frame in '
      'which it changes', (tester) async {
    await pumpShell(tester, home: _home);
    final notifier = tester.container().read(fontProvider.notifier);

    for (final font in [AppFont.plex, AppFont.fira]) {
      await notifier.use(font);
      await tester.pump();
      expect(
        _themeOfHome(tester),
        _theme(Tone.dark, font: font, isMotionReduced: true),
      );

      await tester.pump();
      expect(_themeOfHome(tester), _theme(Tone.dark, font: font));
    }
    await tester.pump(const Duration(seconds: 2));
  });

  testWidgets('another font leaves the motion reduced for who asked for '
      'it', (tester) async {
    reduceMotion(tester);
    await pumpShell(tester, home: _home);

    await tester.container().read(fontProvider.notifier).use(AppFont.plex);

    for (var frame = 0; frame < 3; frame++) {
      await tester.pump();
      expect(
        _themeOfHome(tester),
        _theme(Tone.dark, font: AppFont.plex, isMotionReduced: true),
      );
    }
    await tester.pump(const Duration(seconds: 2));
  });

  testWidgets('the font already in use does not stop what moves', (
    tester,
  ) async {
    await pumpShell(tester, home: _home);

    await tester.container().read(fontProvider.notifier).use(AppFont.geist);
    await tester.pump();

    expect(_themeOfHome(tester), _theme(Tone.dark));
    await tester.pump(const Duration(seconds: 2));
  });

  testWidgets('the theme follows the window to a screen of another scale', (
    tester,
  ) async {
    await pumpShell(tester, home: _home);

    tester.view.devicePixelRatio = 1.5;
    await tester.pump();

    expect(_themeOfHome(tester), _theme(Tone.dark, pixelRatio: 1.5));
  });

  testWidgets('nothing moves when the system asks for less motion', (
    tester,
  ) async {
    reduceMotion(tester);

    await pumpShell(tester, home: _home);

    expect(_themeOfHome(tester), _theme(Tone.dark, isMotionReduced: true));
  });

  testWidgets('nothing moves when Windows asks for less motion, from when the '
      'app comes back', (tester) async {
    var isAsked = false;
    await pumpShell(tester, home: _home, asksForLessMotion: () => isAsked);
    expect(_themeOfHome(tester), _theme(Tone.dark));

    isAsked = true;
    tester.binding
      ..handleAppLifecycleStateChanged(AppLifecycleState.inactive)
      ..handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump();

    expect(_themeOfHome(tester), _theme(Tone.dark, isMotionReduced: true));
  });

  testWidgets('the text keeps its size when the system enlarges it', (
    tester,
  ) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    await pumpShell(tester, home: _home);

    final context = tester.element(find.byWidget(_home));
    expect(MediaQuery.textScalerOf(context), TextScaler.noScaling);
  });
}

TerminalThemeData _themeOfHome(WidgetTester tester) {
  return TerminalTheme.of(tester.element(find.byWidget(_home)));
}

TerminalThemeData _theme(
  Tone tone, {
  AppFont font = AppFont.geist,
  double pixelRatio = 1,
  bool isMotionReduced = false,
}) {
  return TerminalThemeData(
    tone: tone,
    font: font,
    pixelRatio: pixelRatio,
    isMotionReduced: isMotionReduced,
  );
}
