import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/database/app_database_provider.dart';
import 'package:terminasks/domain/tasks/task_status.dart';
import 'package:terminasks/ui/board/day/today_provider.dart';
import 'package:terminasks/ui/board/motion/card_flights_provider.dart';
import 'package:terminasks/ui/status_bar/status_message_provider.dart';

import '../support/database/refused_writes.dart';
import '../support/drag/card_in_hand.dart';
import '../support/motion/day_scene.dart';
import '../support/motion/flying_cards.dart';
import '../support/motion/last_minute.dart';
import '../support/motion/reduce_motion.dart';
import '../support/platform/window_visibility.dart';
import '../support/pump/pump_day.dart';
import '../support/pump/pump_until_done.dart';

const String _refused = 'o banco recusou a gravação; a mudança foi desfeita';

/// Expects the new day with everything in its place and nothing on its way.
void _expectTurned(WidgetTester tester, ProviderContainer container) {
  expect(container.openCode, friday.code);
  expect(cardsIn(tester, TaskStatus.late), hasLength(2));
  expectAllLanded(tester, container);
  expectAllAtRest(tester, ['old0', 'old1', 'new0']);
  expect(container.isTurning, isFalse);
}

/// Expects the window to hide and to come back with nothing to tell.
Future<void> _expectSilentReturn(
  WidgetTester tester,
  ProviderContainer container,
) async {
  hideWindow(tester);
  showWindow(tester);
  await tester.pump();
  expect(container.toasts, isEmpty);
  expect(container.read(statusMessageProvider), isNull);
}

void main() {
  testWidgets('a day that turned with the window hidden is in its place when '
      'it is back, ten minutes later, and only then it is told', (
    tester,
  ) async {
    final (container, clock) = await pumpLastMinute(tester);
    hideWindow(tester);

    await clock.pass(tester, midnight);
    await waitForDatabase(tester);
    clock.time = midnight.add(const Duration(minutes: 10));
    await tester.binding.delayed(const Duration(minutes: 10));
    expect(container.read(todayProvider), friday);
    expect(container.read(cardFlightsProvider), isEmpty);
    expect(container.toasts, isEmpty);

    showWindow(tester);
    await tester.pump();
    expect(container.toasts, [turnText]);
    _expectTurned(tester, container);
    await tester.pump(const Duration(seconds: 1));
    expect(container.toasts, [turnText]);
    await letNoticesLeave(tester);
    await _expectSilentReturn(tester, container);
  });

  testWidgets('of two hidden turns only the last one is told', (tester) async {
    final (container, clock) = await pumpLastMinute(tester);
    hideWindow(tester);
    await clock.pass(tester, midnight);
    await waitForDatabase(tester);
    await clock.pass(tester, DateTime(2026, 12, 26));
    await waitForDatabase(tester);

    showWindow(tester);
    await tester.pump();

    expect(container.openCode, '2026-12-26');
    // With `new0`, which the first one did not take.
    expect(container.toasts, ['virou o dia: 3 tarefas foram para atrasado']);
    await letNoticesLeave(tester);
  });

  testWidgets(
    'a hidden turn is not told when the day turns again as the window '
    'comes back',
    (tester) async {
      final (container, clock) = await pumpLastMinute(tester);
      hideWindow(tester);
      await clock.pass(tester, midnight);
      await waitForDatabase(tester);
      clock.time = DateTime(2026, 12, 26);

      showWindow(tester);
      expect(container.toasts, isEmpty);
      await waitForDatabase(tester);
      await settleTurn(tester);

      expect(container.openCode, '2026-12-26');
      expect(container.toasts, ['virou o dia: 3 tarefas foram para atrasado']);
      await letNoticesLeave(tester);
    },
  );

  testWidgets('a hidden turn that the database refuses says why when the '
      'window is back', (tester) async {
    final (container, clock) = await pumpLastMinute(tester);
    await pumpUntilDone(
      tester,
      () => refuseWrites(container.read(appDatabaseProvider), 'tasks'),
    );
    hideWindow(tester);
    await clock.pass(tester, midnight);
    await waitForDatabase(tester);
    await tester.binding.delayed(const Duration(minutes: 1));
    expect(container.read(statusMessageProvider), isNull);

    showWindow(tester);
    await tester.pump();

    expect(container.read(statusMessageProvider)?.text, _refused);
    expect(container.toasts, isEmpty);
    expect(container.openCode, friday.code);
    await tester.pump(const Duration(milliseconds: 6999));
    expect(container.read(statusMessageProvider)?.text, _refused);
    await tester.pump(instant);
    expect(container.read(statusMessageProvider), isNull);
    await _expectSilentReturn(tester, container);
  });

  testWidgets('a computer that slept past midnight finds the new day as it '
      'wakes', (tester) async {
    final (container, clock) = await pumpLastMinute(tester);
    hideWindow(tester);
    clock.time = DateTime(2026, 12, 25, 8);

    showWindow(tester);
    await waitForDatabase(tester);

    expect(container.toasts, [turnText]);
    _expectTurned(tester, container);
    await letNoticesLeave(tester);
  });

  testWidgets('a window hidden in the middle of the flights has the new day in '
      'its place when it is back', (tester) async {
    final (container, clock) = await pumpLastMinute(tester);
    await strike(tester, clock);
    await tester.pump(const Duration(milliseconds: 300));
    expect(container.read(cardFlightsProvider), hasLength(2));

    hideWindow(tester);
    await waitForDatabase(tester);
    expect(container.isTurning, isFalse);
    expect(container.toasts, isEmpty);
    showWindow(tester);
    await tester.pump();

    expect(container.toasts, [turnText]);
    _expectTurned(tester, container);
    await letNoticesLeave(tester);
  });

  testWidgets('with motion reduced the new day is in its place at once, and it '
      'is told', (tester) async {
    reduceMotion(tester);
    final (container, clock) = await pumpLastMinute(tester);

    await strike(tester, clock);
    expect(container.read(cardFlightsProvider), isEmpty);
    await waitForDatabase(tester);

    _expectTurned(tester, container);
    expect(container.toasts, [turnText]);
    await letNoticesLeave(tester);
  });
}
