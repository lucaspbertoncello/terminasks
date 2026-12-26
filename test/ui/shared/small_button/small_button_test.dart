import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/app_font.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/shared/small_button/small_button.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';
import 'package:terminasks/ui/theme/terminal_colors.dart';
import 'package:terminasks/ui/theme/terminal_tints.dart';

import '../../../support/fonts/letters_row.dart';
import '../../../support/input/add_mouse.dart';
import '../../../support/oracle/layout_expectations.dart';
import '../../../support/pixels/ground_of.dart';
import '../../../support/pixels/style_of.dart';
import '../../../support/pump/pump_small_button.dart';

final Finder _chip = find.byType(SmallButton);

/// The ground, the border and the letters of a chip.
typedef _Look = (Color? ground, Color? border, Color? ink);

_Look _lookOf(WidgetTester tester) => (
  groundOf(tester, _chip),
  borderOf(tester, _chip),
  styleOf(tester, 'excluir')?.color,
);

_Look _atRest(SmallButtonKind kind, TerminalColors colors) => switch (kind) {
  SmallButtonKind.plain ||
  SmallButtonKind.delete => (colors.bg1, colors.line2, colors.fg2),
  SmallButtonKind.confirm => (colors.red, colors.red, colors.onAccent),
  SmallButtonKind.head => (null, colors.line2, colors.fg),
  SmallButtonKind.field => (colors.bg, colors.line2, colors.fg2),
};

_Look _hovered(SmallButtonKind kind, TerminalColors colors) => switch (kind) {
  SmallButtonKind.plain => (colors.bg2, colors.fg3, colors.fg),
  SmallButtonKind.delete => (colors.bg2, colors.red, colors.red),
  SmallButtonKind.confirm => (colors.red, colors.red, colors.onAccent),
  SmallButtonKind.head => (colors.bg3, colors.fg3, colors.fg),
  SmallButtonKind.field => (colors.bg, colors.fg3, colors.fg),
};

/// No part that changes under the mouse has arrived yet.
void _expectOnTheWay(
  WidgetTester tester,
  SmallButtonKind kind,
  TerminalColors colors,
) {
  final (ground, border, ink) = _lookOf(tester);
  final (litGround, litBorder, litInk) = _hovered(kind, colors);
  expect(ground, isNot(litGround));
  expect(border, isNot(litBorder));
  // The letters of the head do not change.
  if (_atRest(kind, colors).$3 != litInk) {
    expect(ink, isNot(litInk));
  }
}

void main() {
  for (final tone in Tone.values) {
    for (final kind in SmallButtonKind.values) {
      testWidgets('${kind.name} at rest and under the mouse, in ${tone.code}', (
        tester,
      ) async {
        final colors = clayPalette(tone);
        await pumpSmallButton(tester, kind: kind, tone: tone);
        expect(_lookOf(tester), _atRest(kind, colors));

        final mouse = await addMouse(tester);
        await mouse.moveTo(tester.getCenter(_chip));
        await tester.pumpAndSettle();

        expect(_lookOf(tester), _hovered(kind, colors));
      });
    }
  }

  for (final (kind, time) in [
    (SmallButtonKind.plain, 120),
    (SmallButtonKind.head, 160),
  ]) {
    testWidgets('${kind.name} lights up in $time ms, letters and all', (
      tester,
    ) async {
      final colors = clayPalette(Tone.dark);
      await pumpSmallButton(tester, kind: kind);
      final mouse = await addMouse(tester);

      await mouse.moveTo(tester.getCenter(_chip));
      await tester.pump();
      await tester.pump(Duration(milliseconds: time ~/ 2));
      _expectOnTheWay(tester, kind, colors);
      // Just before the end: a shorter time would have arrived by now.
      await tester.pump(Duration(milliseconds: time - 10 - time ~/ 2));
      _expectOnTheWay(tester, kind, colors);
      await tester.pump(const Duration(milliseconds: 10));

      expect(_lookOf(tester), _hovered(kind, colors));
    });
  }

  for (final (kind, height, side) in [
    (SmallButtonKind.plain, 24.0, 8.0),
    (SmallButtonKind.delete, 24.0, 8.0),
    (SmallButtonKind.confirm, 24.0, 8.0),
    (SmallButtonKind.head, 28.0, 10.0),
    (SmallButtonKind.field, 26.0, 8.0),
  ]) {
    testWidgets('${kind.name} is $height px high, $side at its sides', (
      tester,
    ) async {
      await pumpSmallButton(tester, kind: kind);

      final chip = tester.getRect(_chip);
      final word = tester.getRect(find.text('excluir'));
      expect(chip.height, height);
      // The side and the border of 1.
      expect(word.left - chip.left, side + 1);
      expect(chip.right - word.right, moreOrLessEquals(side + 1, epsilon: 1));
      // The line of a small one starts right below its border.
      expect(
        lettersRow(tester, find.text('excluir'), AppFont.geist),
        chip.top + (kind == SmallButtonKind.head ? 18 : 17),
      );
      expect(styleOf(tester, 'excluir')?.fontSize, 13);
      expect(styleOf(tester, 'excluir')?.fontWeight, FontWeight.w400);
    });
  }

  for (final isHovered in [false, true]) {
    testWidgets('a chosen field keeps its border and the letters of the '
        'text${isHovered ? ' under the mouse' : ''}', (tester) async {
      final colors = clayPalette(Tone.dark);
      await pumpSmallButton(
        tester,
        kind: SmallButtonKind.field,
        isChosen: true,
      );
      if (isHovered) {
        final mouse = await addMouse(tester);
        await mouse.moveTo(tester.getCenter(_chip));
        await tester.pumpAndSettle();
      }

      final border = TerminalTints(colors, Tone.dark).activeFilterBorder;
      expect(_lookOf(tester), (colors.bg, border, colors.fg));
    });
  }

  testWidgets('its corners are of 4', (tester) async {
    await pumpSmallButton(tester, kind: SmallButtonKind.confirm);

    final box = tester.widget<DecoratedBox>(
      find.descendant(of: _chip, matching: find.byType(DecoratedBox)),
    );
    expect(
      (box.decoration as BoxDecoration).borderRadius,
      BorderRadius.circular(4),
    );
  });

  testWidgets('its box fills whole pixels at 1.25', (tester) async {
    await pumpSmallButton(tester, label: '+ pasta', pixelRatio: 1.25);

    expectWholePixels([tester.getRect(_chip)], 1.25);
  });
}
