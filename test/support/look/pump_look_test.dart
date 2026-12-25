import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';

import '../pixels/capture_pixels.dart';
import 'pump_and_compare.dart';
import 'pump_look.dart';
import 'today_look.dart';

const Key _child = ValueKey('child');
const Rect _at = Rect.fromLTWH(100.6, 50.4, 30.5, 20.25);

void main() {
  final look = TodayLook.read('boardSmallest');

  testWidgets('the child decides its size, from a whole pixel', (tester) async {
    const child = SizedBox(key: _child, width: 7, height: 9);

    await pumpLook(tester, look, child, at: _at, tone: Tone.dark);

    expect(
      tester.getRect(find.byKey(_child)),
      const Rect.fromLTWH(101, 50, 7, 9),
    );
  });

  testWidgets('a child that fills gets the exact size', (tester) async {
    await pumpLook(
      tester,
      look,
      const SizedBox(key: _child),
      at: _at,
      tone: Tone.dark,
      fills: true,
    );

    expect(
      tester.getRect(find.byKey(_child)),
      rectMoreOrLessEquals(const Rect.fromLTWH(101, 50, 30.5, 20.25)),
    );
  });

  for (final tone in Tone.values) {
    testWidgets('the ground is that of the app, ${tone.name}', (tester) async {
      const child = SizedBox(key: _child);
      await pumpLook(tester, look, child, at: _at, tone: tone);

      final pixels = await capturePixels(tester);

      expect((pixels.width, pixels.height), (980, 640));
      expect(pixels.column(0).first, clayPalette(tone).bg);
      expect(TerminalTheme.of(tester.element(find.byKey(_child))).tone, tone);
    });
  }

  testWidgets('motion is reduced only when it is asked for', (tester) async {
    const child = SizedBox(key: _child);
    bool isReduced() {
      final context = tester.element(find.byKey(_child));
      return TerminalTheme.of(context).motion.isReduced;
    }

    for (final isMotionReduced in [true, false]) {
      await pumpLook(
        tester,
        look,
        child,
        at: _at,
        tone: Tone.dark,
        isMotionReduced: isMotionReduced,
      );
      expect(isReduced(), isMotionReduced);

      await pumpAndCompare(
        tester,
        look,
        child,
        at: 'date',
        covers: {'date'},
        isMotionReduced: !isMotionReduced,
      );
      expect(isReduced(), !isMotionReduced);
    }
    await pumpLook(tester, look, child, at: _at, tone: Tone.dark);
    expect(isReduced(), isFalse);
  });
}
