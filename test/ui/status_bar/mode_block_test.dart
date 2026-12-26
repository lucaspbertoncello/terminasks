import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/status_bar/app_mode.dart';
import 'package:terminasks/ui/status_bar/mode_block.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';
import 'package:terminasks/ui/tone/tone_provider.dart';

import '../../support/oracle/layout_expectations.dart';
import '../../support/pixels/ground_of.dart';
import '../../support/pixels/style_of.dart';
import '../../support/pump/pump_bar_part.dart';

final Finder _mode = find.byKey(const ValueKey('mode'));

const Widget _block = Align(
  alignment: Alignment.topLeft,
  child: ModeBlock(AppMode.normal),
);

Widget _blockOf(AppMode mode) {
  return Align(alignment: Alignment.topLeft, child: ModeBlock(mode));
}

void main() {
  for (final tone in Tone.values) {
    testWidgets('says NORMAL over the accent, in ${tone.code}', (tester) async {
      final colors = clayPalette(tone);
      await pumpBarPart(tester, _block, tone: tone);

      final style = styleOf(tester, 'NORMAL');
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

  for (final tone in Tone.values) {
    testWidgets('each mode has its ground, in ${tone.code}', (tester) async {
      final colors = clayPalette(tone);
      final grounds = {
        AppMode.insert: colors.green,
        AppMode.help: colors.yellow,
        AppMode.move: colors.orange,
        AppMode.command: colors.violet,
      };
      for (final MapEntry(key: mode, value: ground) in grounds.entries) {
        await pumpBarPart(tester, _blockOf(mode), tone: tone);
        await tester.pumpAndSettle();

        expect(groundOf(tester, _mode), ground, reason: mode.label);
        expect(styleOf(tester, mode.label)?.color, colors.onAccent);
      }
    });
  }

  testWidgets('its ground crosses to that of the new mode in 200 ms', (
    tester,
  ) async {
    final colors = clayPalette(Tone.dark);
    await pumpBarPart(tester, _block);

    await pumpBarPart(tester, _blockOf(AppMode.insert));
    await tester.pump(const Duration(milliseconds: 100));

    expect(groundOf(tester, _mode), isNot(anyOf(colors.accent, colors.green)));
    await tester.pump(const Duration(milliseconds: 101));
    expect(groundOf(tester, _mode), colors.green);
  });

  testWidgets('a word wider than 9 characters still ends the block on a whole '
      'pixel', (tester) async {
    await pumpBarPart(tester, _blockOf(AppMode.insert), pixelRatio: 1.25);

    final block = tester.getRect(_mode);
    expect(block.width, greaterThan(70));
    expectWholePixels([block], 1.25);
  });
}
