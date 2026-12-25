import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/ui/board/week/day_pulse_provider.dart';

import '../../../support/motion/day_scene.dart';
import '../../../support/motion/reduce_motion.dart';
import '../../../support/motion/trip_scene.dart';
import '../../../support/platform/window_visibility.dart';
import '../../../support/pump/pump_day.dart';
import '../../../support/pump/pump_week.dart';

const Duration _time = Duration(milliseconds: 460);

double _topOf(WidgetTester tester, Day day) {
  return tester.getTopLeft(weekPart('day:${day.code}')).dy;
}

/// How high the tab is when [part] of its jump is gone: it goes up 5 px and
/// comes back, each one in half of the way.
double _heightAt(double part) {
  final way = glide.transform(part);
  return 5 * (way < 0.5 ? way * 2 : (1 - way) * 2);
}

void main() {
  testWidgets('the tab of the day goes 5 px up and comes back in 460 ms, and '
      'the others stand still', (tester) async {
    final container = await pumpDay(tester);
    final top = _topOf(tester, friday);

    container.read(dayPulseProvider.notifier).pulse(friday);
    await tester.pump();

    expect(_topOf(tester, friday), top);
    var now = 0.0;
    for (final part in [0.05, 0.1, 0.25, 0.5, 450 / 460]) {
      await tester.pump(_time * (part - now));
      now = part;
      expect(_topOf(tester, friday), closeTo(top - _heightAt(part), 0.01));
      expect(_topOf(tester, saturday), top);
    }
    await tester.pump(const Duration(milliseconds: 10));
    expect(_topOf(tester, friday), top);
    await tester.pump(const Duration(milliseconds: 1));
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('it jumps again when another task goes there', (tester) async {
    final container = await pumpDay(tester);
    final top = _topOf(tester, friday);
    final pulses = container.read(dayPulseProvider.notifier)..pulse(friday);
    await tester.pump();
    await tester.pump(_time);

    pulses.pulse(friday);
    await tester.pump();
    await tester.pump(_time * 0.1);

    expect(_topOf(tester, friday), lessThan(top - 2));
  });

  testWidgets('a tab that was not on screen does not jump when its week '
      'opens', (tester) async {
    final container = await pumpDay(tester);
    final top = _topOf(tester, friday);
    container.read(dayPulseProvider.notifier).pulse(anotherWeek);
    await tester.pump();

    container.open(anotherWeek);
    await tester.pump();
    await tester.pump(_time * 0.1);

    expect(_topOf(tester, anotherWeek), top);
  });

  testWidgets('the jump does not go on in the tab of another week', (
    tester,
  ) async {
    final container = await pumpDay(tester);
    final top = _topOf(tester, friday);
    container.read(dayPulseProvider.notifier).pulse(friday);
    await tester.pump();
    await tester.pump(_time * 0.1);
    expect(_topOf(tester, friday), lessThan(top - 2));

    container.open(friday.addDays(7));
    await tester.pump();

    expect(_topOf(tester, friday.addDays(7)), top);
  });

  testWidgets('with motion reduced it stands still', (tester) async {
    reduceMotion(tester);
    final container = await pumpDay(tester);
    final top = _topOf(tester, friday);

    container.read(dayPulseProvider.notifier).pulse(friday);
    await tester.pump();

    expect(_topOf(tester, friday), top);
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('a task that went there with the window hidden makes no jump '
      'later', (tester) async {
    final container = await pumpDay(tester);
    final top = _topOf(tester, friday);

    hideWindow(tester);
    container.read(dayPulseProvider.notifier).pulse(friday);
    showWindow(tester);
    await tester.pump();
    await tester.pump(_time * 0.1);

    expect(_topOf(tester, friday), top);
  });
}
