import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/tasks/tasks_repository_provider.dart';
import 'package:terminasks/domain/tasks/task_status.dart';
import 'package:terminasks/ui/board/motion/card_flights_provider.dart';

import '../../../support/drag/card_in_hand.dart';
import '../../../support/fakes/held_tasks_repository.dart';
import '../../../support/motion/day_scene.dart' show glide;
import '../../../support/motion/flying_cards.dart';
import '../../../support/motion/moving_card.dart';
import '../../../support/motion/reduce_motion.dart';
import '../../../support/platform/window_visibility.dart';
import '../../../support/pump/pump_cards.dart';
import '../../../support/pump/pump_cursor.dart';
import '../../../support/pump/pump_day.dart';
import '../../../support/tasks/tasks_in_a_row.dart';

const Duration _nearlyOver = Duration(milliseconds: 10);
const Duration _instant = Duration(milliseconds: 1);

void main() {
  testWidgets('it falls to the frame in 280 ms, to its size, and no other copy '
      'takes off', (tester) async {
    final container = await pumpCursor(tester);
    final hand = await CardInHand.take(tester, 'task0');
    await hand.bringTo(const Offset(1600, 500));
    await tester.pump(const Duration(seconds: 1));
    final from = tester.getRect(draggedCopy);
    final frame = slotOf(tester, 'task0');

    await hand.drop();

    void expectAt(double way) {
      expect(
        tester.getRect(draggedCopy),
        rectMoreOrLessEquals(Rect.lerp(from, frame, way)!, epsilon: 1.05),
      );
      expect(placeholder, findsOneWidget);
      expect(container.read(cardFlightsProvider), isEmpty);
    }

    expectAt(0);
    await tester.pump(fallTime * 0.25);
    expectAt(glide.transform(0.25));
    await tester.pump(fallTime * 0.75 - _nearlyOver);
    expectAt(glide.transform(270 / 280));
    await tester.pump(_nearlyOver + _instant);

    expect(draggedCopy, findsNothing);
    expect(placeholder, findsNothing);
    expect(tester.getRect(cardPart('task0')), frame);
    expect(container.read(cardFlightsProvider), isEmpty);
    await settleDrop(tester);
    expectAllLanded(tester, container);
  });

  for (final isReduced in [false, true]) {
    testWidgets('until the database answers, the frame waits in the new place '
        'and the card is not seen where it was'
        '${isReduced ? ', with motion reduced' : ''}', (tester) async {
      if (isReduced) {
        reduceMotion(tester);
      }
      final container = await pumpDay(
        tester,
        tasks: tasksInARow(TaskStatus.doing, 3),
        overrides: [heldTasksRepository],
      );
      final hand = await CardInHand.take(tester, 'task0');
      await hand.bringTo(const Offset(1600, 500));

      await hand.drop();
      for (var step = 0; step < 40; step++) {
        await tester.pump(const Duration(milliseconds: 20));
        expect(cardsIn(tester, TaskStatus.done), ['task0']);
        expect(cardsIn(tester, TaskStatus.doing), ['task1', 'task2']);
        expect(isVeiled(tester, cardPart('task0')), isTrue);
      }
      expect(isDragging(container), isTrue);
      final repository =
          container.read(tasksRepositoryProvider) as HeldTasksRepository;
      repository.answer();
      for (var turn = 0; turn < 30; turn++) {
        await tester.pump(Duration.zero);
        expect(cardsIn(tester, TaskStatus.done), ['task0']);
        expect(cardsIn(tester, TaskStatus.doing), ['task1', 'task2']);
      }

      expect(isDragging(container), isFalse);
      expect(isVeiled(tester, cardPart('task0')), isFalse);
      expect(tester.getRect(cardPart('task0')), slotOf(tester, 'task0'));
      await settleDrop(tester);
      expectAllLanded(tester, container);
    });
  }

  testWidgets('a second drag waits for its own answer from the database', (
    tester,
  ) async {
    final container = await pumpDay(
      tester,
      tasks: tasksInARow(TaskStatus.doing, 3),
      overrides: [heldTasksRepository],
    );
    final repository =
        container.read(tasksRepositoryProvider) as HeldTasksRepository;
    final first = await CardInHand.take(tester, 'task0');
    await first.bringTo(const Offset(1600, 500));
    await first.drop();
    repository.answer();
    await settleDrop(tester);
    expect(isDragging(container), isFalse);
    repository.hold();

    final second = await CardInHand.take(tester, 'task1');
    await second.bringTo(const Offset(1600, 700));
    await second.drop();
    await tester.pump(wholeFall);
    await waitForDatabase(tester);

    expect(isDragging(container), isTrue);
    expect(cardsIn(tester, TaskStatus.done), ['task0', 'task1']);
    repository.answer();
    await settleDrop(tester);
    expect(isDragging(container), isFalse);
    expect(cardsIn(tester, TaskStatus.done), ['task0', 'task1']);
    expectAllLanded(tester, container);
  });

  testWidgets('with motion reduced the card is there at once', (tester) async {
    reduceMotion(tester);
    final container = await pumpCursor(tester);
    final hand = await CardInHand.take(tester, 'task0');
    await hand.bringTo(const Offset(1600, 500));

    await hand.drop();

    expect(isDragging(container), isFalse);
    expect(draggedCopy, findsNothing);
    expect(tester.getRect(cardPart('task0')), slotOf(tester, 'task0'));
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('the window hidden in the middle of the fall shows the card in '
      'its place in the first frame', (tester) async {
    final container = await pumpCursor(tester);
    final hand = await CardInHand.take(tester, 'task0');
    await hand.bringTo(const Offset(1600, 500));
    await hand.drop();
    await tester.pump(fallTime * 0.25);

    hideWindow(tester);
    await tester.binding.delayed(const Duration(seconds: 5));
    showWindow(tester);
    await tester.pump();

    expect(draggedCopy, findsNothing);
    expect(cardsIn(tester, TaskStatus.done), contains('task0'));
    expect(tester.getRect(cardPart('task0')), slotOf(tester, 'task0'));
    await settleDrop(tester);
    expectAllLanded(tester, container);
  });
}
