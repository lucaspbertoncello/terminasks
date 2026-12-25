import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/board/day/open_day_provider.dart';
import 'package:terminasks/ui/board/selection/selected_task_provider.dart';

import '../../../support/cursor/drawn_cursor.dart';
import '../../../support/cursor/framed_card.dart';
import '../../../support/motion/reduce_motion.dart';
import '../../../support/pump/pump_cursor.dart';
import '../../../support/pump/pump_day.dart';

const Duration _fade = Duration(milliseconds: 160);
const Duration _slide = Duration(milliseconds: 200);

void main() {
  testWidgets('it goes away in 160 ms, where it was, with its task', (
    tester,
  ) async {
    final container = await pumpCursor(tester, selected: 'task1');
    final place = borderAround(tester, 'task1');

    container.read(selectedTaskProvider.notifier).clear();
    await tester.pump();
    expect(drawnCursor(tester)?.opacity, 1);
    await tester.pump();
    await tester.pump(_fade * 0.5);

    final (:border, :opacity, corner: _, ring: _) = drawnCursor(tester)!;
    expect(border, rectMoreOrLessEquals(place));
    expect(opacity, closeTo(1 - Curves.ease.transform(0.5), 0.005));
    expect(await isFramed(tester, 'task1'), isFalse);
    await tester.pump(_fade * 0.5);
    expect(drawnCursor(tester)?.opacity, 0);
    await tester.pump(const Duration(milliseconds: 1));
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('the ring goes away along with the border', (tester) async {
    final container = await pumpCursor(tester, selected: 'task1');
    final whole = drawnCursor(tester)!.ring;
    expect(whole.a, greaterThan(0));

    container.read(selectedTaskProvider.notifier).clear();
    await tester.pump();
    await tester.pump();
    for (final way in [0.25, 0.5, 0.75]) {
      await tester.pump(_fade * 0.25);
      final left = 1 - Curves.ease.transform(way);
      expect(drawnCursor(tester)!.ring.a, closeTo(whole.a * left, 0.005));
    }
    await tester.pump(_fade * 0.25);

    expect(drawnCursor(tester)!.ring.a, 0);
  });

  testWidgets('it comes back whole while it was going away', (tester) async {
    final container = await pumpCursor(tester, selected: 'task1');
    container.read(selectedTaskProvider.notifier).clear();
    await tester.pump();
    await tester.pump();
    await tester.pump(_fade * 0.5);

    container.read(selectedTaskProvider.notifier).select('done0');
    await tester.pump();

    expect(await isFramed(tester, 'done0'), isTrue);
    await tester.pump(_fade);
    expect(await isFramed(tester, 'done0'), isTrue);
  });

  testWidgets('one frame without its card, which nobody saw, and it slides '
      'from where it was', (tester) async {
    final container = await pumpCursor(tester, selected: 'task1');
    final selection = container.read(selectedTaskProvider.notifier);
    final (from, to) = (
      borderAround(tester, 'task1'),
      borderAround(tester, 'done0'),
    );

    selection.clear();
    await tester.pump();
    selection.select('done0');
    await tester.pump();

    expect(await isFramed(tester, 'task1'), isTrue);
    await tester.pump();
    await tester.pump(_slide * 0.5);
    final (:border, :opacity, corner: _, ring: _) = drawnCursor(tester)!;
    final way = const Cubic(0.2, 0.8, 0.2, 1).transform(0.5);
    final expected = Rect.lerp(from, to, way)!;
    expect(border, rectMoreOrLessEquals(expected, epsilon: 0.01));
    expect(opacity, 1);
  });

  testWidgets('once it has begun to go away, it appears in the new place', (
    tester,
  ) async {
    final container = await pumpCursor(tester, selected: 'task1');
    final selection = container.read(selectedTaskProvider.notifier);
    selection.clear();
    await tester.pump();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 10));

    selection.select('done0');
    await tester.pump();

    expect(await isFramed(tester, 'done0'), isTrue);
  });

  testWidgets('another day takes it away, and the day of the task brings it '
      'back', (tester) async {
    final container = await pumpCursor(tester, selected: 'task1');
    final days = container.read(openDayProvider.notifier);
    final day = container.read(openDayProvider);

    days.open(day.addDays(1));
    await waitForDatabase(tester);
    await tester.pump(_fade);
    expect(drawnCursor(tester)?.opacity, 0);
    days.open(day);
    await waitForDatabase(tester);
    // The card comes in with its day.
    await tester.pump(const Duration(seconds: 1));

    expect(container.read(selectedTaskProvider), 'task1');
    expect(await isFramed(tester, 'task1'), isTrue);
  });

  testWidgets('with motion reduced it is in its place at once, and gone at '
      'once', (tester) async {
    reduceMotion(tester);
    final container = await pumpCursor(tester, selected: 'task0');

    container.read(selectedTaskProvider.notifier).select('done0');
    await tester.pump();

    expect(await isFramed(tester, 'done0'), isTrue);
    expect(tester.hasRunningAnimations, isFalse);

    container.read(selectedTaskProvider.notifier).clear();
    await tester.pump();

    expect(await isFramed(tester, 'done0'), isFalse);
    expect(drawnCursor(tester), isNull);
    expect(tester.hasRunningAnimations, isFalse);

    // Nor does it come back when the person lets things move again.
    tester.platformDispatcher.clearAccessibilityFeaturesTestValue();
    await tester.pump();
    expect(drawnCursor(tester), isNull);
  });
}
