import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/tasks/task_status.dart';
import 'package:terminasks/domain/views/app_view.dart';
import 'package:terminasks/ui/board/day/today_provider.dart';
import 'package:terminasks/ui/views/view_provider.dart';

import '../support/drag/card_in_hand.dart';
import '../support/input/press_character.dart';
import '../support/motion/day_scene.dart';
import '../support/motion/flying_cards.dart';
import '../support/motion/last_minute.dart';
import '../support/platform/on_windows.dart';
import '../support/pump/pump_agenda_day.dart';
import '../support/pump/pump_cards.dart';
import '../support/pump/pump_day.dart';
import '../support/pump/pump_heatmap.dart';
import '../support/tasks/day_of.dart';

void main() {
  testWidgets('a board that leaves the screen in the middle of the flights '
      'still has the turn saved, and the keys are back', (tester) async {
    final (container, clock) = await pumpLastMinute(tester);
    await strike(tester, clock);
    await tester.pump(const Duration(milliseconds: 300));
    expect(flyingCopy('old0'), findsOneWidget);

    // Nothing in the app takes the board away while the day turns.
    container.read(viewProvider.notifier).state = AppView.agenda;
    await waitForDatabase(tester);

    expect(container.isTurning, isFalse);
    expect(container.read(todayProvider), friday);
    expect(container.openCode, friday.code);
    expect(await dayOf(tester, container, 'old0'), friday);
    expect(container.toasts, [turnText]);
    await pressCharacter(tester, 'V');
    await waitForDatabase(tester);
    await settleTurn(tester);
    expect(cardsIn(tester, TaskStatus.late), hasLength(2));
    expectAllLanded(tester, container);
    await letNoticesLeave(tester);
  }, variant: onWindows);

  testWidgets('a board that leaves while the late cards arrive ends the turn', (
    tester,
  ) async {
    final (container, clock) = await pumpLastMinute(tester);
    await strike(tester, clock);
    await letLeave(tester);
    await letDayIn(tester);
    await tester.pump(lateDelay);
    await tester.pump(flyIn * 0.3);
    expect(container.isTurning, isTrue);

    container.read(viewProvider.notifier).state = AppView.agenda;
    await waitForDatabase(tester);

    expect(container.isTurning, isFalse);
    expect(container.toasts, [turnText]);
    await letNoticesLeave(tester);
  });

  testWidgets('in the second night with the app open the late cards also come '
      'from the tab', (tester) async {
    final (container, clock) = await pumpLastMinute(tester);
    await strike(tester, clock);
    await settleTurn(tester);
    await letNoticesLeave(tester);

    clock.reach(tester, DateTime(2026, 12, 26));
    await tester.pump();
    await letLeave(tester, count: 3);
    await letDayIn(tester);
    for (final id in ['old0', 'old1', 'new0']) {
      expect(isVeiled(tester, cardPart(id)), isTrue, reason: id);
    }
    expect(container.isTurning, isTrue);
    await settleTurn(tester);

    expect(container.openCode, '2026-12-26');
    expect(container.isTurning, isFalse);
    expectAllLanded(tester, container);
    await letNoticesLeave(tester);
  });

  for (final (view, pane) in [
    (AppView.agenda, agendaPane),
    (AppView.heatmap, heatmapBox),
  ]) {
    testWidgets('with the ${view.name} on the screen the day turns with '
        'nothing in the air, and the new today opens', (tester) async {
      final (container, clock) = await pumpLastMinute(tester, view: view);
      expect(pane, findsOneWidget);

      await strike(tester, clock);
      await waitForDatabase(tester);

      expect(flyingCopy('old0'), findsNothing);
      expect(container.read(todayProvider), friday);
      expect(container.openCode, friday.code);
      expect(container.isTurning, isFalse);
      expect(container.toasts, [turnText]);
      expect(await dayOf(tester, container, 'old0'), friday);
      await letNoticesLeave(tester);
    });
  }
}
