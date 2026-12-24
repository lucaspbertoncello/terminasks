import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/status_bar/mode_block.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';
import 'package:terminasks/ui/tone/tone_provider.dart';

import '../../support/ground_of.dart';
import '../../support/pump_bar_part.dart';

final Finder _mode = find.byKey(const ValueKey('mode'));

const Widget _block = Align(alignment: Alignment.topLeft, child: ModeBlock());

void main() {
  for (final tone in Tone.values) {
    testWidgets('says NORMAL over the accent, in ${tone.code}', (tester) async {
      final colors = clayPalette(tone);
      await pumpBarPart(tester, _block, tone: tone);

      final style = tester
          .renderObject<RenderParagraph>(find.text('NORMAL'))
          .text
          .style;
      expect(style?.color, colors.onAccent);
      expect(style?.fontSize, 13);
      expect(style?.fontWeight, FontWeight.w700);
      expect(style?.letterSpacing, moreOrLessEquals(0.78));
      expect(
        _mode,
        paints..rrect(
          color: colors.accent,
          rrect: RRect.fromLTRBR(0, 0, 70, 20, const Radius.circular(3)),
        ),
      );
    });
  }

  testWidgets('is 9 characters wide and 20 px high, the word centered', (
    tester,
  ) async {
    await pumpBarPart(tester, _block);

    final block = tester.getRect(_mode);
    final word = tester.getRect(find.text('NORMAL'));
    expect(block, const Rect.fromLTWH(0, 0, 70, 20));
    expect(word.center.dx, moreOrLessEquals(block.center.dx));
    expect(word.center.dy, moreOrLessEquals(block.center.dy));
  });

  testWidgets('its ground crosses to the new tone in 200 ms', (tester) async {
    final from = clayPalette(Tone.dark).accent;
    final to = clayPalette(Tone.light).accent;
    final container = await pumpBarPart(tester, _block);

    await container.read(toneProvider.notifier).toggle();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(groundOf(tester, _mode), isNot(anyOf(from, to)));
    await tester.pump(const Duration(milliseconds: 100));
    expect(groundOf(tester, _mode), to);
    await tester.pump(const Duration(seconds: 2));
  });
}
