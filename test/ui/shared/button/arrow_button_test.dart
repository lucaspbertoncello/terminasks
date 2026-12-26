import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/shared/button/arrow_button.dart';
import 'package:terminasks/ui/shared/glyph/terminal_glyph.dart';
import 'package:terminasks/ui/shared/glyph/terminal_glyph_shape.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';

import '../../../support/input/has_focus.dart';
import '../../../support/pixels/style_of.dart';
import '../../../support/pump/pump_themed.dart';

void main() {
  testWidgets('it is as large as its room and says its name, not its glyph', (
    tester,
  ) async {
    var presses = 0;
    await pumpThemed(
      tester,
      Align(
        alignment: Alignment.topLeft,
        child: SizedBox.square(
          dimension: 28,
          child: ArrowButton(
            '»',
            semanticLabel: 'Próximo mês',
            onPressed: () => presses++,
          ),
        ),
      ),
    );

    await tester.tapAt(const Offset(26, 26));

    expect(presses, 1);
    expect(
      tester.getSemantics(find.byType(ArrowButton)),
      isSemantics(label: 'Próximo mês', isButton: true),
    );
  });

  testWidgets('it may have a shape drawn on it, and a focus from outside', (
    tester,
  ) async {
    final focus = FocusNode();
    addTearDown(focus.dispose);
    await pumpThemed(
      tester,
      Align(
        alignment: Alignment.topLeft,
        child: SizedBox.square(
          dimension: 28,
          child: ArrowButton.drawn(
            TerminalGlyphShape.next,
            semanticLabel: 'Próximo mês',
            focusNode: focus,
            onPressed: () {},
          ),
        ),
      ),
    );

    focus.requestFocus();
    await tester.pump();

    final glyph = tester.widget<TerminalGlyph>(find.byType(TerminalGlyph));
    expect(glyph.shape, TerminalGlyphShape.next);
    expect(find.byType(Text), findsNothing);
    expect(hasFocus(tester, find.byType(FocusableActionDetector)), isTrue);
  });

  testWidgets('its glyph is written in the style that it is given, semibold '
      'and faint', (tester) async {
    await pumpThemed(
      tester,
      Align(
        alignment: Alignment.topLeft,
        child: SizedBox.square(
          dimension: 28,
          child: ArrowButton(
            '»',
            semanticLabel: 'Próximo ano',
            textStyle: const TextStyle(fontSize: 13),
            onPressed: () {},
          ),
        ),
      ),
    );

    final style = styleOf(tester, '»');

    expect(style?.fontSize, 13);
    expect(style?.fontWeight, FontWeight.w600);
    expect(style?.color, clayPalette(Tone.dark).fg3);
  });
}
