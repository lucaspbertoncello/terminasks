import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/shared/button/terminal_button.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';
import 'package:terminasks/ui/theme/terminal_colors.dart';

import '../../../support/input/add_mouse.dart';
import '../../../support/oracle/layout_expectations.dart';
import '../../../support/pixels/ground_of.dart';
import '../../../support/pixels/style_of.dart';
import '../../../support/pump/pump_themed.dart';

final Finder _button = find.byType(TerminalButton);

/// A button named `fechar`, alone in the corner of the screen.
Widget _corner({
  VoidCallback onPressed = _ignore,
  bool hasInitialFocus = false,
}) {
  return Align(
    alignment: Alignment.topLeft,
    child: TerminalButton(
      label: 'fechar',
      onPressed: onPressed,
      hasInitialFocus: hasInitialFocus,
    ),
  );
}

void main() {
  testWidgets('a click presses it once, at once', (tester) async {
    var presses = 0;
    await pumpThemed(tester, _corner(onPressed: () => presses++));

    await tester.tap(_button, kind: PointerDeviceKind.mouse);
    await tester.pump();

    expect(presses, 1);
  });

  testWidgets('is read by its label, as a button', (tester) async {
    await pumpThemed(tester, _corner());

    expect(
      tester.getSemantics(_button),
      isSemantics(label: 'fechar', isButton: true, hasToggledState: false),
    );
  });

  testWidgets('takes the focus when it appears only if asked to', (
    tester,
  ) async {
    var presses = 0;
    await pumpThemed(tester, _corner(onPressed: () => presses++));
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    expect(presses, 0);

    await tester.pumpWidget(const SizedBox());
    await pumpThemed(
      tester,
      _corner(onPressed: () => presses++, hasInitialFocus: true),
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    expect(presses, 1);
  });

  testWidgets('is 30 px high, with 1.2 characters at each side', (
    tester,
  ) async {
    await pumpThemed(tester, _corner());

    // Six characters of 9, two sides of 11 and two borders of 1.
    expect(tester.getRect(_button), const Rect.fromLTWH(0, 0, 78, 30));
    // The line of 24 is in the middle of the 30.
    expect(tester.getTopLeft(find.text('fechar')), const Offset(12, 3));
  });

  testWidgets('the label is never wrapped nor cut', (tester) async {
    await pumpThemed(tester, _corner(), pixelRatio: 1.25);

    final label = tester.renderObject<RenderParagraph>(find.text('fechar'));
    expect(label.softWrap, isFalse);
    expect(label.overflow, TextOverflow.visible);
  });

  for (final tone in Tone.values) {
    testWidgets('lights up under the mouse in 160 ms, in ${tone.code}', (
      tester,
    ) async {
      final colors = clayPalette(tone);
      await pumpThemed(tester, _corner(), tone: tone);
      final mouse = await addMouse(tester);
      await mouse.moveTo(const Offset(960, 540));
      await tester.pumpAndSettle();
      _expectAtRest(tester, colors);

      await mouse.moveTo(tester.getCenter(_button));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 80));
      final halfway = Curves.ease.transform(0.5);
      expect(groundOf(tester, _button), Color.lerp(null, colors.bg3, halfway));
      expect(
        _borderColor(tester),
        Color.lerp(colors.line2, colors.fg3, halfway),
      );

      await tester.pump(const Duration(milliseconds: 70));
      expect(groundOf(tester, _button), isNot(anyOf(isNull, colors.bg3)));
      expect(_borderColor(tester), isNot(anyOf(colors.line2, colors.fg3)));

      await tester.pump(const Duration(milliseconds: 10));
      expect(groundOf(tester, _button), colors.bg3);
      expect(_borderColor(tester), colors.fg3);
      expect(styleOf(tester, 'fechar')?.color, colors.fg);

      await mouse.moveTo(const Offset(960, 540));
      await tester.pumpAndSettle();
      _expectAtRest(tester, colors);
    });
  }

  testWidgets('lights up at once when motion is reduced', (tester) async {
    final colors = clayPalette(Tone.dark);
    await pumpThemed(tester, _corner(), isMotionReduced: true);
    final mouse = await addMouse(tester);
    await mouse.moveTo(const Offset(960, 540));
    await tester.pumpAndSettle();
    _expectAtRest(tester, colors);

    await mouse.moveTo(tester.getCenter(_button));
    await tester.pump();

    expect(groundOf(tester, _button), colors.bg3);
    expect(_borderColor(tester), colors.fg3);
  });

  testWidgets('the border and the focus ring have corners of 4', (
    tester,
  ) async {
    await pumpThemed(tester, _corner(hasInitialFocus: true));
    // The ring comes with the first key.
    await tester.sendKeyEvent(LogicalKeyboardKey.shiftLeft);
    await tester.pump();

    expect(_box(tester).borderRadius, BorderRadius.circular(4));
    final ring = RRect.fromLTRBR(-2, -2, 80, 32, const Radius.circular(6));
    expect(
      _button,
      paints
        ..drrect(color: clayPalette(Tone.dark).line2)
        ..drrect(
          outer: ring.inflate(1),
          inner: ring,
          color: clayPalette(Tone.dark).accent,
        ),
    );
  });

  for (final pixelRatio in [1.25, 1.5, 1.75]) {
    testWidgets('fills whole pixels, with a border of one, at $pixelRatio', (
      tester,
    ) async {
      await pumpThemed(tester, _corner(), pixelRatio: pixelRatio);

      expectWholePixels([tester.getRect(_button)], pixelRatio);
      final border = _box(tester).border;
      expect(border?.top.width, moreOrLessEquals(1 / pixelRatio));
      expect(border?.isUniform, isTrue);
    });
  }
}

void _expectAtRest(WidgetTester tester, TerminalColors colors) {
  expect(groundOf(tester, _button), isNull);
  expect(_borderColor(tester), colors.line2);
  final style = styleOf(tester, 'fechar');
  expect(style?.color, colors.fg);
  expect(style?.fontSize, 15);
  expect(style?.fontWeight, FontWeight.w400);
}

/// The box painted behind the label.
BoxDecoration _box(WidgetTester tester) {
  final box = tester.widget<DecoratedBox>(
    find.descendant(of: _button, matching: find.byType(DecoratedBox)),
  );
  return box.decoration as BoxDecoration;
}

Color? _borderColor(WidgetTester tester) => _box(tester).border?.top.color;

void _ignore() {}
