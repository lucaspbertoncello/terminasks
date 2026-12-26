import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/tasks/task_status.dart';
import 'package:terminasks/ui/board/day/today_provider.dart';
import 'package:terminasks/ui/board/layer/board_layer.dart';
import 'package:terminasks/ui/board/layer/open_layer_provider.dart';
import 'package:terminasks/ui/board/layer/task_form_target.dart';
import 'package:terminasks/ui/board/motion/card_flights_provider.dart';

import '../support/drag/card_in_hand.dart';
import '../support/input/click_on.dart';
import '../support/motion/day_scene.dart';
import '../support/motion/flying_cards.dart';
import '../support/motion/last_minute.dart';
import '../support/motion/moving_card.dart';
import '../support/motion/trip_scene.dart';
import '../support/platform/on_windows.dart';
import '../support/platform/window_visibility.dart';
import '../support/pump/pump_cards.dart';
import '../support/pump/pump_day.dart';
import '../support/pump/pump_layers.dart';
import '../support/tasks/day_of.dart';

void main() {
  testWidgets('with the form open nothing moves under it, and what is saved is '
      'of the new today', (tester) async {
    final (container, clock) = await pumpLastMinute(tester);
    await openNewTask(tester);
    await writeText(tester, 'Comprar terra');
    final places = [slotOf(tester, 'old0'), slotOf(tester, 'old1')];

    await strike(tester, clock);
    await waitForDatabase(tester);
    expect(container.read(todayProvider), friday);
    expect(container.toasts, [turnText]);
    expect(container.read(cardFlightsProvider), isEmpty);
    await tester.pump(const Duration(milliseconds: 500));
    expect([slotOf(tester, 'old0'), slotOf(tester, 'old1')], places);
    expectAllAtRest(tester, ['old0', 'old1', 'done0']);
    expect(formBox, findsOneWidget);

    await clickOn(tester, find.byKey(const ValueKey('submit')));
    await settleLayer(tester);

    // The form still says the day before, which is late for the new today.
    expect(container.read(openLayerProvider), isNull);
    expect(container.openCode, today.code);
    expect(cardPart('old0'), findsNothing);
    container.open(friday);
    await settleLayer(tester);
    expect(
      cardTitles(tester, status: TaskStatus.late),
      contains('Comprar terra'),
    );
    await letNoticesLeave(tester);
  }, variant: onWindows);

  testWidgets('with the form open a hidden turn leaves the open day under it', (
    tester,
  ) async {
    final (container, clock) = await pumpLastMinute(tester);
    container
        .read(openLayerProvider.notifier)
        .open(const TaskFormLayer(NewTaskTarget()));
    await waitForDatabase(tester);
    hideWindow(tester);

    await clock.pass(tester, midnight);
    await waitForDatabase(tester);
    showWindow(tester);
    await tester.pump();

    expect(container.read(todayProvider), friday);
    expect(container.openCode, '2026-12-24');
    expect(container.toasts, [turnText]);
    await letNoticesLeave(tester);
  });

  testWidgets('with another day open the turn is only told, and the day '
      'stays', (tester) async {
    final (container, clock) = await pumpLastMinute(tester);
    container.open(friday);
    await settleLayer(tester);

    await strike(tester, clock);
    await waitForDatabase(tester);

    expect(container.isTurning, isFalse);
    expect(container.read(cardFlightsProvider), isEmpty);
    expect(container.openCode, friday.code);
    expect(cardsIn(tester, TaskStatus.late), hasLength(2));
    expect(container.toasts, [turnText]);
    await settleTurn(tester);
    expectAllLanded(tester, container);
    await letNoticesLeave(tester);
  });

  testWidgets('a card dragged past midnight is dropped first, and then turns '
      'late with the others', (tester) async {
    final (container, clock) = await pumpLastMinute(
      tester,
      tasks: tasksOn(today, TaskStatus.todo, 2, 'old'),
    );
    final hand = await CardInHand.take(tester, 'old0');
    await hand.bringOver(TaskStatus.todo, 'old1', above: -5);

    await clock.pass(tester, midnight);
    await waitForDatabase(tester);
    expect(isDragging(container), isTrue);
    expect(container.read(todayProvider), today);
    expect(container.toasts, isEmpty);
    expect(await dayOf(tester, container, 'old1'), today);

    await hand.drop();
    expect(container.read(todayProvider), today);
    await tester.pump(wholeFall);
    await waitForDatabase(tester);
    await settleTurn(tester);

    expect(container.read(todayProvider), friday);
    expect(container.openCode, friday.code);
    expect(cardsIn(tester, TaskStatus.late), unorderedEquals(['old0', 'old1']));
    expect(container.toasts, [turnText]);
    expectAllLanded(tester, container);
    await letNoticesLeave(tester);
  });

  testWidgets('a clock put back to yesterday opens it as any other day', (
    tester,
  ) async {
    final (container, clock) = await pumpLastMinute(tester);

    clock.reach(tester, DateTime(2026, 12, 23, 12));
    await tester.pump();
    expect(container.isTurning, isFalse);
    expect(container.read(cardFlightsProvider), isEmpty);
    await tester.pump(dayOut * 0.5);
    expect(asideOf(tester, 'old0'), greaterThan(1));
    await settleTurn(tester);

    expect(container.openCode, '2026-12-23');
    expect(container.toasts, isEmpty);
    expect(await dayOf(tester, container, 'old0'), today);
  });
}
