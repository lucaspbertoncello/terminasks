import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';
import 'package:terminasks/ui/theme/terminal_motion.dart';
import 'package:terminasks/ui/tone/tone_provider.dart';
import 'package:terminasks/ui/tone/tone_switch.dart';

import '../../support/oracle/layout_expectations.dart';
import '../../support/pixels/ground_of.dart';
import '../../support/pump/pump_bar_part.dart';

final Finder _switch = find.byKey(const ValueKey('toneSwitch'));
final Finder _knob = find.byKey(const ValueKey('toneKnob'));

// The ground, the two cells and the knob, in this order.
final Finder _boxes = find.descendant(
  of: _switch,
  matching: find.byType(DecoratedBox),
);

/// A switch that follows the tone of the app, as the button makes it do.
final Widget _following = Align(
  alignment: Alignment.topLeft,
  child: Consumer(
    builder: (_, ref, _) => ToneSwitch(tone: ref.watch(toneProvider)),
  ),
);

void main() {
  testWidgets('has two cells in a box of 30 by 16', (tester) async {
    final colors = clayPalette(Tone.dark);
    await pumpBarPart(tester, _following);

    expect(tester.getRect(_switch), const Rect.fromLTWH(0, 0, 30, 16));
    expect(
      _switch,
      paints
        // The ground stops under the border, half a line inside.
        ..rrect(color: colors.bg)
        ..drrect(
          color: colors.line2,
          outer: RRect.fromLTRBR(0, 0, 30, 16, const Radius.circular(4)),
        )
        ..rrect(
          color: colors.line2,
          rrect: RRect.fromLTRBR(4, 4, 12, 12, const Radius.circular(2)),
        )
        ..rrect(
          color: colors.line2,
          rrect: RRect.fromLTRBR(18, 4, 26, 12, const Radius.circular(2)),
        )
        ..rrect(color: colors.fg2),
    );
  });

  testWidgets('the knob covers the left cell in the dark', (tester) async {
    await pumpBarPart(tester, _following);

    expect(tester.getRect(_knob), const Rect.fromLTWH(4, 4, 8, 8));
    expect(groundOf(tester, _knob), clayPalette(Tone.dark).fg2);
  });

  testWidgets('the knob covers the right cell in the light', (tester) async {
    await pumpBarPart(tester, _following, tone: Tone.light);

    expect(tester.getRect(_knob), const Rect.fromLTWH(18, 4, 8, 8));
    expect(groundOf(tester, _knob), clayPalette(Tone.light).accent);
  });

  testWidgets('the knob slides and takes the new color', (tester) async {
    final container = await pumpBarPart(tester, _following);

    await container.read(toneProvider.notifier).toggle();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    final glide = const TerminalMotion(isReduced: false).glide;
    expect(
      tester.getRect(_knob).left,
      moreOrLessEquals(4 + 14 * glide.transform(100 / 320), epsilon: 0.01),
    );
    expect(
      groundOf(tester, _knob),
      isNot(anyOf(clayPalette(Tone.dark).fg2, clayPalette(Tone.light).accent)),
    );
    // The color takes 300 ms and the slide, 320.
    await tester.pump(const Duration(milliseconds: 150));
    expect(groundOf(tester, _knob), isNot(clayPalette(Tone.light).accent));
    await tester.pump(const Duration(milliseconds: 50));
    expect(groundOf(tester, _knob), clayPalette(Tone.light).accent);
    expect(tester.getRect(_knob).left, lessThan(18));
    await tester.pump(const Duration(milliseconds: 20));
    expect(tester.getRect(_knob).left, 18);
    await tester.pump(const Duration(seconds: 2));
  });

  testWidgets('it jumps when motion is reduced', (tester) async {
    final container = await pumpBarPart(
      tester,
      _following,
      isMotionReduced: true,
    );

    await container.read(toneProvider.notifier).toggle();
    await tester.pump();
    await tester.pump();

    expect(tester.getRect(_knob).left, 18);
    expect(groundOf(tester, _knob), clayPalette(Tone.light).accent);
    await tester.pump(const Duration(seconds: 2));
  });

  for (final tone in Tone.values) {
    testWidgets('its boxes fill whole pixels at 1.25, in ${tone.code}', (
      tester,
    ) async {
      await pumpBarPart(tester, _following, tone: tone, pixelRatio: 1.25);

      expect(_boxes, findsNWidgets(4));
      expectWholePixels([
        tester.getRect(_switch),
        for (var i = 0; i < 4; i++) tester.getRect(_boxes.at(i)),
      ], 1.25);
    });
  }

  testWidgets('its border is one physical pixel at 1.25', (tester) async {
    await pumpBarPart(tester, _following, pixelRatio: 1.25);

    final ground = tester.widget<DecoratedBox>(_boxes.first);
    expect(
      (ground.decoration as BoxDecoration).border?.dimensions,
      const EdgeInsets.all(0.8),
    );
  });
}
