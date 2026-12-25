import 'package:flutter/animation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';

import '../../../support/motion/box_scale_of.dart';
import '../../../support/pixels/style_of.dart';
import '../../../support/pump/pump_cards.dart';
import '../../../support/tasks/standing_tasks.dart';

const Duration _pop = Duration(milliseconds: 300);
const Duration _late = Duration(milliseconds: 10);
const Curve _back = Cubic(0.34, 1.42, 0.64, 1);

double _scaleOf(WidgetTester tester) => boxScaleOf(tester, doneTask.id);

double _scaleAt(double progress) => 1.4 - 0.4 * _back.transform(progress);

Future<void> _show(
  WidgetTester tester, {
  required int pops,
  bool isMotionReduced = false,
}) {
  return pumpCards(tester, [
    testCard(doneTask, boxPops: pops),
  ], isMotionReduced: isMotionReduced);
}

void main() {
  testWidgets('each pop takes the box from 1.4 to its size, in the green of '
      'what is done', (tester) async {
    await _show(tester, pops: 0);
    expect(_scaleOf(tester), 1);

    for (final pops in [1, 2]) {
      await _show(tester, pops: pops);
      expect(_scaleOf(tester), closeTo(1.4, 0.001));
      expect(styleOf(tester, '[x]')?.color, clayPalette(Tone.dark).green);
      await tester.pump(_pop * 0.5);
      expect(_scaleOf(tester), closeTo(_scaleAt(0.5), 0.001));
      expect(_scaleOf(tester), lessThan(1));
      await tester.pump(_pop * 0.5 - _late);
      final last = 1 - _late.inMilliseconds / _pop.inMilliseconds;
      expect(_scaleOf(tester), closeTo(_scaleAt(last), 0.0005));
      await tester.pump(_late);
      expect(_scaleOf(tester), 1);
      await tester.pump(const Duration(milliseconds: 1));
      expect(tester.hasRunningAnimations, isFalse);
    }
  });

  testWidgets('a card that is drawn again, or that comes after a pop, does not '
      'pop', (tester) async {
    await _show(tester, pops: 3);
    expect(_scaleOf(tester), 1);

    await _show(tester, pops: 3);
    expect(_scaleOf(tester), 1);
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('with motion reduced, the box does not pop', (tester) async {
    await _show(tester, pops: 0, isMotionReduced: true);

    await _show(tester, pops: 1, isMotionReduced: true);

    expect(_scaleOf(tester), 1);
    expect(tester.hasRunningAnimations, isFalse);
  });
}
