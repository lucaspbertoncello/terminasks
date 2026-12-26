import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/tasks/tasks_repository_provider.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/ui/board/day/today_provider.dart';

import '../support/drag/block_in_hand.dart';
import '../support/fakes/watched_tasks_repository.dart';
import '../support/motion/held_turn.dart';
import '../support/motion/last_minute.dart';
import '../support/platform/on_windows.dart';
import '../support/pump/pump_agenda_day.dart';

void main() {
  for (final (name, day) in [
    ('a thursday', Day(2026, 12, 24)),
    // The week that is open changes with the day.
    ('a sunday', Day(2026, 12, 27)),
  ]) {
    final next = day.addDays(1);

    testWidgets('a block in the hand at the midnight of $name is saved where '
        'it is dropped, and only then the day turns, all of it', (
      tester,
    ) async {
      final (container, clock) = await pumpEndOf(tester, day);
      final hand = await BlockInHand.take(tester, 'noon');
      await hand.bringBy(const Offset(0, 4 * quarterHeight));

      await passMidnight(tester, clock, day);
      await tester.pump();
      expect(agendaTargetOf(tester), '${day.code} 13:00-15:00');
      expect(container.read(todayProvider), day);
      expect(container.openCode, day.code);

      await hand.drop();
      await settleTurn(tester);

      final tasks =
          container.read(tasksRepositoryProvider) as WatchedTasksRepository;
      final saved = tasks.saved.first;
      expect('${saved.day.code} ${saved.startTime}', '${day.code} 13:00');
      final task = await tester.runAsync(() => tasks.find('noon'));
      expect((task?.day, task?.lateFromDay), (next, day));
      expect(container.read(todayProvider), next);
      expect(container.openCode, next.code);
      expect(container.toasts, [oneTurnedText]);
      expect(agendaDragOf(tester), isNull);
      await letNoticesLeave(tester);
    }, variant: onWindows);

    testWidgets('while the turn of $name is being saved no block is taken, and '
        'after it one is', (tester) async {
      final (container, clock) = await pumpEndOf(tester, day);
      final gate = holdWrites(container);
      await passMidnight(tester, clock, day);
      expect(container.read(todayProvider), day);
      final place = tester.getRect(agendaBlock('noon'));

      for (final take in [BlockInHand.take, BlockInHand.stretch]) {
        final idle = await take(tester, 'noon');
        await idle.bringBy(const Offset(0, 4 * quarterHeight));
        expect(agendaDragOf(tester), isNull);
        expect(tester.getRect(agendaBlock('noon')), place);
        await idle.loseMouse();
      }

      gate.complete();
      await settleTurn(tester);
      expect(container.openCode, next.code);
      final hand = await BlockInHand.take(tester, 'next');
      await hand.bringBy(const Offset(0, 4 * quarterHeight));
      expect(agendaTargetOf(tester), '${next.code} 13:00-15:00');
      await hand.drop();
      await letNoticesLeave(tester);
    }, variant: onWindows);

    testWidgets('a block pressed before the midnight of $name is not taken '
        'while the turn is being saved', (tester) async {
      final (container, clock) = await pumpEndOf(tester, day);
      final gate = holdWrites(container);
      final hand = await BlockInHand.press(
        tester,
        tester.getCenter(agendaBlock('noon', 'title')),
      );

      await passMidnight(tester, clock, day);
      await hand.bringBy(const Offset(20, 0));

      expect(agendaDragOf(tester), isNull);
      await hand.loseMouse();
      gate.complete();
      await settleTurn(tester);
      await letNoticesLeave(tester);
    }, variant: onWindows);
  }

  // In a week that stays open, or the block leaves the screen with it.
  testWidgets('a block pressed while the turn is being saved is not taken '
      'after it either', (tester) async {
    final (container, clock) = await pumpEndOf(tester, Day(2026, 12, 24));
    final gate = holdWrites(container);
    await passMidnight(tester, clock, Day(2026, 12, 24));
    final hand = await BlockInHand.press(
      tester,
      tester.getCenter(agendaBlock('next', 'title')),
    );

    gate.complete();
    await settleTurn(tester);
    expect(container.isTurning, isFalse);
    final place = tester.getRect(agendaBlock('next'));
    await hand.bringBy(const Offset(0, 4 * quarterHeight));

    expect(agendaDragOf(tester), isNull);
    expect(tester.getRect(agendaBlock('next')), place);
    await hand.loseMouse();
    await letNoticesLeave(tester);
  }, variant: onWindows);
}
