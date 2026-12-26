import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/shared/glyph/terminal_glyph.dart';
import 'package:terminasks/ui/shared/glyph/terminal_glyph_shape.dart';
import 'package:terminasks/ui/shared/small_button/small_button.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';
import 'package:terminasks/ui/theme/terminal_typography.dart';

import '../../../support/input/add_mouse.dart';
import '../../../support/oracle/layout_expectations.dart';
import '../../../support/pixels/style_of.dart';
import '../../../support/pump/pump_small_button.dart';

const String _label = 'pasta: casa';

final Finder _chip = find.byType(SmallButton);
final Finder _arrow = find.byType(TerminalGlyph);

void main() {
  testWidgets('one that opens a list ends with the arrow, a letter after the '
      'words', (tester) async {
    await pumpSmallButton(tester, label: _label, opensList: true);

    final word = tester.getRect(find.text(_label));
    final arrow = tester.getRect(_arrow);
    expect(
      tester.widget<TerminalGlyph>(_arrow).shape,
      TerminalGlyphShape.expand,
    );
    expect(arrow.left - word.right, moreOrLessEquals(7.8, epsilon: 1));
    // The side and the border of 1.
    expect(tester.getRect(_chip).right - arrow.right, 9);
    // In the middle of the line of the words.
    expect(arrow.center.dy, word.top + TerminalTypography.bodyLine / 2);
    expect(tester.getSize(_chip).height, 24);
  });

  testWidgets('any other has no arrow', (tester) async {
    await pumpSmallButton(tester, label: _label);

    expect(_arrow, findsNothing);
  });

  testWidgets('the arrow has the ink of the words, also under the mouse', (
    tester,
  ) async {
    final colors = clayPalette(Tone.dark);
    await pumpSmallButton(tester, label: _label, opensList: true);
    Color? ink() => DefaultTextStyle.of(tester.element(_arrow)).style.color;
    expect(ink(), colors.fg2);

    final mouse = await addMouse(tester);
    await mouse.moveTo(tester.getCenter(_chip));
    await tester.pumpAndSettle();

    expect(ink(), colors.fg);
    expect(styleOf(tester, _label)?.color, colors.fg);
  });

  for (final pixelRatio in [1.0, 1.25]) {
    testWidgets('in a room that is too short the words are cut, and the arrow '
        'stays whole, at $pixelRatio', (tester) async {
      await pumpSmallButton(tester, label: _label, opensList: true);
      final whole = tester.getSize(_arrow).width;

      await pumpSmallButton(
        tester,
        label: '$_label ' * 5,
        opensList: true,
        maxWidth: 160,
        pixelRatio: pixelRatio,
      );
      await tester.pumpAndSettle();

      final chip = tester.getRect(_chip);
      final words = tester.widget<Text>(find.textContaining(_label));
      expect(chip.width, 160);
      expectWholePixels([chip], pixelRatio);
      expect(words.overflow, TextOverflow.ellipsis);
      expect(tester.getSize(_arrow).width, moreOrLessEquals(whole, epsilon: 1));
      expect(
        chip.right - tester.getRect(_arrow).right,
        moreOrLessEquals(9, epsilon: 1),
      );
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('the screen reader hears whether the list is open, and not the '
      'arrow', (tester) async {
    for (final isExpanded in [true, false]) {
      await pumpSmallButton(
        tester,
        label: _label,
        opensList: true,
        isExpanded: isExpanded,
      );

      expect(
        tester.getSemantics(_chip),
        isSemantics(
          label: _label,
          isButton: true,
          hasExpandedState: true,
          isExpanded: isExpanded,
        ),
      );
    }
  });

  testWidgets('and nothing of a list of one that opens none', (tester) async {
    await pumpSmallButton(tester, label: _label);

    expect(tester.getSemantics(_chip), isSemantics(hasExpandedState: false));
  });
}
