import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/shared/glyph/terminal_glyph.dart';
import 'package:terminasks/ui/shared/glyph/terminal_glyph_shape.dart';
import 'package:terminasks/ui/shared/tag/routine_tag.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';

import '../../../support/input/show_tooltip.dart';
import '../../../support/oracle/layout_expectations.dart';
import '../../../support/pixels/capture_pixels.dart';
import '../../../support/pixels/compare_colors.dart';
import '../../../support/pixels/style_of.dart';
import '../../../support/pump/pump_themed.dart';

final Finder _tag = find.byType(RoutineTag);
final Finder _loop = find.byType(TerminalGlyph);

void main() {
  for (final tone in Tone.values) {
    for (final isDone in [false, true]) {
      testWidgets('the loop and the word have one color, '
          '${isDone ? 'paler when done' : 'when open'}: ${tone.code}', (
        tester,
      ) async {
        final colors = clayPalette(tone);
        final ink = isDone ? colors.fg3 : colors.fg2;
        await _pump(tester, isDone: isDone, tone: tone);

        final style = styleOf(tester, 'fixa')!;
        expect((style.color, style.fontSize), (ink, 13));
        expect(style.fontWeight, FontWeight.w400);
        expect(
          tester.widget<TerminalGlyph>(_loop).shape,
          TerminalGlyphShape.loop,
        );
        // Where the head of the arrow is thick, 4 px below the top of the loop.
        final drawn = (await capturePixels(tester)).at(11, 7);
        expect(isCloseColor(drawn, ink, 3), isTrue, reason: colorCode(drawn));
      });
    }
  }

  testWidgets('the loop is 4 px before the word, in the middle of its line', (
    tester,
  ) async {
    await _pump(tester);

    expect(tester.getRect(_loop), const Rect.fromLTWH(0, 3, 14, 14));
    expect(tester.getTopLeft(find.text('fixa')), const Offset(18, 0));
    expect(tester.getSize(_tag).height, 20);
  });

  for (final pixelRatio in [1.25, 1.5]) {
    testWidgets('it falls on whole pixels at $pixelRatio', (tester) async {
      await _pump(tester, pixelRatio: pixelRatio);

      expectWholePixels([
        tester.getRect(_tag),
        tester.getRect(_loop),
      ], pixelRatio);
    });
  }

  testWidgets('its tooltip says what it is, also between the two', (
    tester,
  ) async {
    await _pump(tester);

    await showTooltip(tester, const Offset(16, 10));

    expect(find.text('tarefa fixa: se repete sozinha'), findsOneWidget);
  });
}

Future<void> _pump(
  WidgetTester tester, {
  bool isDone = false,
  Tone tone = Tone.dark,
  double pixelRatio = 1,
}) {
  return pumpThemed(
    tester,
    RepaintBoundary(
      key: capturedKey,
      child: ColoredBox(
        color: clayPalette(tone).bg2,
        child: Align(
          alignment: Alignment.topLeft,
          child: RoutineTag(isDone: isDone),
        ),
      ),
    ),
    tone: tone,
    pixelRatio: pixelRatio,
  );
}
