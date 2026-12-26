import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/database/app_database_provider.dart';
import 'package:terminasks/data/tasks/tasks_repository_provider.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/tasks/task_status.dart';
import 'package:terminasks/ui/status_bar/status_message_provider.dart';

import '../../../support/database/refused_writes.dart';
import '../../../support/drag/card_in_hand.dart';
import '../../../support/input/has_focus.dart';
import '../../../support/motion/change_board.dart';
import '../../../support/motion/flying_cards.dart';
import '../../../support/motion/moving_card.dart';
import '../../../support/motion/trip_scene.dart';
import '../../../support/pump/pump_cards.dart';
import '../../../support/pump/pump_columns.dart';
import '../../../support/pump/pump_cursor.dart';
import '../../../support/pump/pump_day.dart';
import '../../../support/pump/pump_until_done.dart';
import '../../../support/tasks/standing_tasks.dart';

void main() {
  testWidgets('a write that is refused leaves the board at once as the '
      'database has it, with the card selected, and says why', (tester) async {
    final container = await pumpCursor(tester);
    final database = container.read(appDatabaseProvider);
    await tester.runAsync(() => refuseChanges(database, 'task0'));
    final places = [
      for (final id in ['task0', 'task1', 'task2']) slotOf(tester, id),
    ];
    final hand = await CardInHand.take(tester, 'task0');
    await hand.bringTo(const Offset(1600, 500));
    await tester.pump(const Duration(seconds: 1));

    await hand.drop();
    await tester.pump(wholeFall);

    expect(isDragging(container), isFalse);
    for (final (index, id) in ['task0', 'task1', 'task2'].indexed) {
      expect(tester.getRect(cardPart(id)), places[index]);
    }
    expect(
      container.read(statusMessageProvider)?.text,
      'o banco recusou a gravação; a mudança foi desfeita',
    );
    await settleDrop(tester);
    expect(container.selected, 'task0');
    expect(hasFocus(tester, cardPart('task0')), isTrue);
    expectAllLanded(tester, container);
    await tester.pump(const Duration(seconds: 10));
  });

  testWidgets('a new place in its own column that is refused puts every card '
      'back at once, with no slide', (tester) async {
    final container = await pumpCursor(tester);
    final database = container.read(appDatabaseProvider);
    await tester.runAsync(() => refuseChanges(database, 'task0'));
    final places = [
      for (final id in ['task0', 'task1', 'task2']) slotOf(tester, id),
    ];
    final hand = await CardInHand.take(tester, 'task0');
    await hand.bringOver(TaskStatus.doing, 'task1', above: 5);
    await tester.pump(dragRoom);
    expect(cardsIn(tester, TaskStatus.doing), ['task1', 'task0', 'task2']);

    await hand.drop();
    await tester.pump(wholeFall);

    expect(isDragging(container), isFalse);
    for (final (index, id) in ['task0', 'task1', 'task2'].indexed) {
      expect(tester.getRect(cardPart(id)), places[index]);
    }
    await settleDrop(tester);
    expectAllLanded(tester, container);
    await tester.pump(const Duration(seconds: 10));
  });

  testWidgets('the late ones do not take a done task whose deadline is still '
      'to come: it is back at once, and selected', (tester) async {
    final task = doneTask.copyWith(lateFromDay: () => Day(2026, 12, 22));
    final container = await pumpDay(tester, tasks: [task]);
    final hand = await CardInHand.take(tester, 't1');
    await hand.bringTo(tester.getCenter(columnOf(TaskStatus.late)));
    expect(cardsIn(tester, TaskStatus.late), ['t1']);

    await hand.drop();
    await tester.pump(wholeFall);
    await tester.pump();

    expect(isDragging(container), isFalse);
    expect(columnOf(TaskStatus.late), findsNothing);
    expect(cardsIn(tester, TaskStatus.done), ['t1']);
    expect(tester.getRect(cardPart('t1')), slotOf(tester, 't1'));
    await settleDrop(tester);
    final saved = await pumpUntilDone(
      tester,
      () => container.read(tasksRepositoryProvider).find('t1'),
    );
    expect(saved, task);
    expect(container.selected, 't1');
    expect(hasFocus(tester, cardPart('t1')), isTrue);
    expectAllLanded(tester, container);
  });

  testWidgets('a task that was deleted meanwhile leaves the board once it is '
      'dropped', (tester) async {
    final container = await pumpCursor(tester);
    final hand = await CardInHand.take(tester, 'task0');
    await hand.bringTo(const Offset(1600, 500));
    await changeBoard(tester, container, (tasks) => tasks.delete('task0'));

    await hand.drop();
    await settleDrop(tester);

    expect(isDragging(container), isFalse);
    expect(cardPart('task0'), findsNothing);
    expect(cardsIn(tester, TaskStatus.doing), ['task1', 'task2']);
    expectAllLanded(tester, container);
  });
}
