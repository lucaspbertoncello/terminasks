import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/tasks/tasks_repository_provider.dart';
import 'package:terminasks/domain/tasks/task_status.dart';
import 'package:terminasks/ui/board/filters/search_focus_provider.dart';

import '../../../support/drag/card_in_hand.dart';
import '../../../support/input/has_focus.dart';
import '../../../support/motion/box_scale_of.dart';
import '../../../support/motion/change_board.dart';
import '../../../support/motion/day_scene.dart' show glide;
import '../../../support/motion/flying_cards.dart';
import '../../../support/motion/moving_card.dart';
import '../../../support/motion/reduce_motion.dart';
import '../../../support/motion/trip_scene.dart';
import '../../../support/platform/on_windows.dart';
import '../../../support/platform/window_visibility.dart';
import '../../../support/pump/pump_cards.dart';
import '../../../support/pump/pump_cursor.dart';
import '../../../support/pump/pump_until_done.dart';
import '../../../support/tasks/tasks_in_a_row.dart';

const Offset _overDone = Offset(1600, 500);

Future<void> _pressEscape(WidgetTester tester, CardInHand _) async {
  await tester.sendKeyEvent(LogicalKeyboardKey.escape);
  await tester.pump();
}

/// Another window takes the focus.
Future<void> _loseWindow(WidgetTester tester, CardInHand _) async {
  tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
  addTearDown(() => showWindow(tester));
  await tester.pump();
}

/// Expects the task that was dragged to be as it was, in its place and
/// selected.
Future<void> _expectBack(
  WidgetTester tester,
  ProviderContainer container,
) async {
  expect(isDragging(container), isFalse);
  expect(cardsIn(tester, TaskStatus.doing), ['task0', 'task1', 'task2']);
  final saved = await pumpUntilDone(
    tester,
    () => container.read(tasksRepositoryProvider).find('task0'),
  );
  expect(saved, tasksInARow(TaskStatus.doing, 1).single);
  expect(container.selected, 'task0');
  expectAllLanded(tester, container);
}

void main() {
  for (final (name, end) in [
    ('Esc', _pressEscape),
    (
      'a mouse that the system takes away',
      (WidgetTester _, CardInHand hand) => hand.loseMouse(),
    ),
    ('the right button', (WidgetTester _, CardInHand h) => h.pressRight()),
    ('another window that takes the focus', _loseWindow),
  ]) {
    testWidgets('$name takes the card back to its place, and saves nothing', (
      tester,
    ) async {
      final container = await pumpCursor(tester);
      final place = slotOf(tester, 'task0');
      final hand = await CardInHand.take(tester, 'task0');
      await hand.bringTo(_overDone);
      await tester.pump(const Duration(seconds: 1));
      final from = tester.getRect(draggedCopy);
      final risen = topOf(tester, 'task1');

      await end(tester, hand);

      expect(cardsIn(tester, TaskStatus.doing), ['task0', 'task1', 'task2']);
      expect(topOf(tester, 'task1'), risen);
      await tester.pump(fallTime * 0.5);
      expect(
        tester.getRect(draggedCopy),
        rectMoreOrLessEquals(
          Rect.lerp(from, place, glide.transform(0.5))!,
          // A column may be 1 px wider than the next one.
          epsilon: 1.05,
        ),
      );
      expect(
        topOf(tester, 'task1'),
        inExclusiveRange(risen, slotOf(tester, 'task1').top),
      );
      await tester.pump(wholeFall - fallTime * 0.5);
      expect(draggedCopy, findsNothing);
      expect(tester.getRect(cardPart('task0')), place);
      expect(topOf(tester, 'task1'), slotOf(tester, 'task1').top);
      await hand.release();
      await settleDrop(tester);
      await _expectBack(tester, container);
    }, variant: onWindows);
  }

  testWidgets('Esc is of the drag also while the search has the focus, and '
      'does nothing else', (tester) async {
    final container = await pumpCursor(tester);
    final search = container.read(searchFocusProvider);
    final hand = await CardInHand.take(tester, 'task0');
    search.requestFocus();
    await tester.pump();

    await _pressEscape(tester, hand);
    await tester.pump(wholeFall);
    expect(isDragging(container), isFalse);
    expect(search.hasFocus, isTrue);

    await hand.release();
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pump();
    expect(search.hasFocus, isFalse);
  }, variant: onWindows);

  testWidgets('with motion reduced the card is back at once', (tester) async {
    reduceMotion(tester);
    final container = await pumpCursor(tester);
    final hand = await CardInHand.take(tester, 'task0');
    await hand.bringTo(_overDone);

    await _pressEscape(tester, hand);

    expect(draggedCopy, findsNothing);
    await tester.pump();
    expect(tester.hasRunningAnimations, isFalse);
    await hand.release();
    await settleDrop(tester);
    await _expectBack(tester, container);
  }, variant: onWindows);

  testWidgets('after another card was dropped, the one that is cancelled is '
      'the one to go on from, and the other stays in its place', (
    tester,
  ) async {
    final container = await pumpCursor(tester);
    final first = await CardInHand.take(tester, 'task0');
    await first.bringTo(_overDone);
    await first.drop();
    await settleDrop(tester);
    final place = tester.getRect(cardPart('task0'));
    final second = await CardInHand.take(tester, 'task1');
    await second.bringTo(_overDone + const Offset(0, 200));

    await _pressEscape(tester, second);
    for (var step = 0; step < 40; step++) {
      await tester.pump(const Duration(milliseconds: 20));
      expect(cardsIn(tester, TaskStatus.doing), ['task1', 'task2']);
      expect(tester.getRect(cardPart('task0')), place);
      expect(boxScaleOf(tester, 'task0'), 1);
    }

    expect(isDragging(container), isFalse);
    expect(container.selected, 'task1');
    expect(hasFocus(tester, cardPart('task1')), isTrue);
    await second.release();
    await settleDrop(tester);
  }, variant: onWindows);

  testWidgets('what changed in the database meanwhile shows only once the card '
      'is back, and moves', (tester) async {
    final container = await pumpCursor(tester);
    final hand = await CardInHand.take(tester, 'task0');
    await hand.bringTo(_overDone);

    await changeBoard(tester, container, (tasks) => tasks.delete('task1'));
    await tester.pump(const Duration(seconds: 1));
    expect(cardsIn(tester, TaskStatus.doing), ['task1', 'task2']);
    await _pressEscape(tester, hand);
    await tester.pump(wholeFall);
    await tester.pump();
    expect(isDragging(container), isFalse);
    expect(opacityOf(tester, 'task1'), 1);
    await tester.pump(const Duration(milliseconds: 100));
    expect(opacityOf(tester, 'task1'), inExclusiveRange(0, 1));
    await hand.release();
    await settleDrop(tester);

    expect(cardsIn(tester, TaskStatus.doing), ['task0', 'task2']);
    expectAllLanded(tester, container);
  }, variant: onWindows);
}
