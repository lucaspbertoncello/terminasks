import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/board/day/day_turning_provider.dart';

import '../../../support/fakes/fake_turn_motion.dart';
import '../../../support/motion/last_minute.dart';
import '../../../support/motion/trip_scene.dart';
import '../../../support/pump/pump_day.dart';

/// Shows the app and strikes midnight, with [motion] in the place of the stage.
Future<ProviderContainer> _strikeWith(
  WidgetTester tester,
  FakeTurnMotion motion,
) async {
  final (container, clock) = await pumpLastMinute(tester);
  container.read(dayTurningProvider.notifier).attach(motion);
  await strike(tester, clock);
  return container;
}

void main() {
  testWidgets('cards that never get to the tab hold the turn for 1 s more than '
      'they should take', (tester) async {
    final motion = FakeTurnMotion();
    final container = await _strikeWith(tester, motion);
    final time = dayFlight + leaveStep + const Duration(seconds: 1);

    await tester.pump(time - instant);
    await waitForDatabase(tester);
    expect(container.openCode, '2026-12-24');

    await tester.pump(instant);
    await waitForDatabase(tester);
    expect(container.openCode, '2026-12-25');
    motion.endArriving();
    await settleTurn(tester);
    await letNoticesLeave(tester);
  });

  testWidgets('cards that never arrive hold the keys for 1 s more than they '
      'should take', (tester) async {
    final motion = FakeTurnMotion()..endLeaving();
    final container = await _strikeWith(tester, motion);
    await waitForDatabase(tester);
    expect(container.openCode, '2026-12-25');
    const dayInDelay = Duration(milliseconds: 130);
    final time =
        dayInDelay +
        lateDelay +
        flyIn +
        arriveStep +
        const Duration(seconds: 1);

    await tester.pump(time - instant);
    expect(container.isTurning, isTrue);
    expect(container.toasts, isEmpty);

    await tester.pump(instant);
    expect(container.isTurning, isFalse);
    expect(container.toasts, [turnText]);
    await settleTurn(tester);
    await letNoticesLeave(tester);
  });
}
