import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';
import 'package:terminasks/ui/window/window_button.dart';
import 'package:terminasks/ui/window/window_buttons.dart';
import 'package:terminasks/ui/window/window_glyph_painter.dart';

import '../../support/fake_app_window.dart';
import '../../support/pressable_subject.dart';

final Finder _minimize = find.byType(WindowButton).at(0);
final Finder _maximize = find.byType(WindowButton).at(1);
final Finder _close = find.byType(WindowButton).at(2);

void main() {
  testWidgets('each one says what it does and does it at once', (tester) async {
    final window = await pumpInWindow(tester, const WindowButtons());

    for (final (button, label, call) in [
      (_minimize, 'minimizar', 'minimize'),
      (_maximize, 'maximizar', 'toggleMaximized'),
      (_close, 'fechar', 'close'),
    ]) {
      window.calls.clear();
      expect(tester.getSemantics(button), isSemantics(label: label));

      await tester.tap(button, kind: PointerDeviceKind.mouse);
      await tester.pump();

      expect(window.calls, [call]);
    }
  });

  testWidgets('the middle one restores while the window is maximized', (
    tester,
  ) async {
    final window = await pumpInWindow(tester, const WindowButtons());
    expect(_glyphsOf(tester), [
      WindowGlyph.minimize,
      WindowGlyph.maximize,
      WindowGlyph.close,
    ]);

    window.isMaximized.value = true;
    await tester.pump();

    expect(tester.getSemantics(_maximize), isSemantics(label: 'restaurar'));
    expect(_glyphsOf(tester)[1], WindowGlyph.restore);

    window.isMaximized.value = false;
    await tester.pump();

    expect(tester.getSemantics(_maximize), isSemantics(label: 'maximizar'));
    expect(_glyphsOf(tester)[1], WindowGlyph.maximize);
  });

  testWidgets('Tab reaches none of them', (tester) async {
    final window = await pumpInWindow(tester, const WindowButtons());

    for (var i = 0; i < 3; i++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    }

    expect(window.calls, isEmpty);
  });

  for (final tone in Tone.values) {
    testWidgets('they light up under the mouse, close in red, in '
        '${tone.code}', (tester) async {
      final colors = clayPalette(tone);
      await pumpInWindow(tester, const WindowButtons(), tone: tone);
      final mouse = await addMouse(tester);

      for (final (button, ground, ink) in [
        (_minimize, colors.bg3, colors.fg),
        (_maximize, colors.bg3, colors.fg),
        (_close, colors.red, colors.onAccent),
      ]) {
        await mouse.moveTo(const Offset(960, 540));
        await tester.pump();
        expect(_groundOf(tester, button), isNull);
        expect(_painterOf(tester, button).color, colors.fg2);

        await mouse.moveTo(tester.getCenter(button));
        await tester.pump();
        expect(_groundOf(tester, button), ground);
        expect(_painterOf(tester, button).color, ink);
      }
    });
  }

  testWidgets('the glyph is 10 px, in the middle', (tester) async {
    await pumpInWindow(tester, const WindowButtons());

    expect(
      tester.getRect(_glyphIn(_minimize)),
      const Rect.fromLTWH(18, 15, 10, 10),
    );
  });
}

Finder _glyphIn(Finder button) {
  return find.descendant(
    of: button,
    matching: find.byWidgetPredicate(
      (widget) => widget is CustomPaint && widget.painter is WindowGlyphPainter,
    ),
  );
}

WindowGlyphPainter _painterOf(WidgetTester tester, Finder button) {
  final paint = tester.widget<CustomPaint>(_glyphIn(button));
  return paint.painter as WindowGlyphPainter;
}

List<WindowGlyph> _glyphsOf(WidgetTester tester) {
  return [
    for (final button in [_minimize, _maximize, _close])
      _painterOf(tester, button).glyph,
  ];
}

Color? _groundOf(WidgetTester tester, Finder button) {
  final box = tester.widget<DecoratedBox>(
    find.descendant(of: button, matching: find.byType(DecoratedBox)),
  );
  return (box.decoration as BoxDecoration).color;
}
