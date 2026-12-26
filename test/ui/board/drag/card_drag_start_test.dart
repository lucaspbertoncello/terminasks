import 'package:flutter/gestures.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/tasks/task_status.dart';
import 'package:terminasks/ui/board/layer/board_layer.dart';
import 'package:terminasks/ui/board/layer/open_layer_provider.dart';
import 'package:terminasks/ui/board/layer/task_form_target.dart';
import 'package:terminasks/ui/board/selection/selected_task_provider.dart';

import '../../../support/drag/card_in_hand.dart';
import '../../../support/input/scroll_with_two_fingers.dart';
import '../../../support/input/turn_wheel.dart';
import '../../../support/motion/moving_card.dart';
import '../../../support/platform/on_windows.dart';
import '../../../support/pump/pump_cards.dart';
import '../../../support/pump/pump_day.dart';
import '../../../support/tasks/tasks_in_a_row.dart';

Future<ProviderContainer> _pumpCards(WidgetTester tester, {int count = 3}) {
  return pumpDay(tester, tasks: tasksInARow(TaskStatus.doing, count));
}

void main() {
  testWidgets('up to 5 px it is a click, which selects, and after that the '
      'card leaves a frame in its place', (tester) async {
    final container = await _pumpCards(tester);
    final press = tester.getCenter(cardPart('task1', 'title'));
    final mouse = await tester.startGesture(
      press,
      kind: PointerDeviceKind.mouse,
    );

    await mouse.moveTo(press + const Offset(3, -4));
    await tester.pump();
    expect(container.read(selectedTaskProvider), 'task1');
    expect(isDragging(container), isFalse);
    expect(draggedCopy, findsNothing);

    await mouse.moveTo(press + const Offset(4, -4));
    await tester.pump();
    expect(isDragging(container), isTrue);
    expect(draggedCopy, findsOneWidget);
    expect(tester.getRect(placeholder), slotOf(tester, 'task1'));
    expect(cardsIn(tester, TaskStatus.doing), ['task0', 'task1', 'task2']);
    await mouse.up();
    await settleDrop(tester);
  });

  for (final part in ['box', 'move']) {
    testWidgets('the mouse that goes down on $part and moves takes nothing', (
      tester,
    ) async {
      final container = await _pumpCards(tester);

      final mouse = await tester.startGesture(
        tester.getCenter(cardPart('task1', part)),
        kind: PointerDeviceKind.mouse,
      );
      await mouse.moveBy(const Offset(0, 60));
      await tester.pump();

      expect(isDragging(container), isFalse);
      await mouse.up();
      await tester.pump();
    });
  }

  // The two fingers go back up: the column starts already down.
  for (final (name, start, scroll, goesDown) in [
    ('two fingers on a trackpad', 200.0, scrollWithTwoFingers, false),
    (
      'a finger',
      0.0,
      (WidgetTester tester, Offset place) =>
          tester.dragFrom(place, const Offset(0, -60)),
      true,
    ),
  ]) {
    testWidgets('$name over a card scroll the column, and take no card', (
      tester,
    ) async {
      final container = await _pumpCards(tester, count: 30);
      final place = tester.getCenter(cardPart('task3', 'title'));
      await turnWheel(tester, place, Offset(0, start));
      final before = topOf(tester, 'task3');

      await scroll(tester, place);
      await tester.pump();

      expect(
        topOf(tester, 'task3'),
        goesDown ? lessThan(before) : greaterThan(before),
      );
      expect(isDragging(container), isFalse);
    });
  }

  for (final (name, layer) in const [
    ('a form', TaskFormLayer(NewTaskTarget())),
    ('the help', HelpLayer()),
  ]) {
    testWidgets('$name that opens before the mouse moves keeps the card in its '
        'place', (tester) async {
      final container = await _pumpCards(tester);
      final mouse = await tester.startGesture(
        tester.getCenter(cardPart('task1', 'title')),
        kind: PointerDeviceKind.mouse,
      );
      container.read(openLayerProvider.notifier).open(layer);

      await mouse.moveBy(const Offset(0, 60));
      await tester.pump();

      expect(isDragging(container), isFalse);
      await mouse.up();
    });
  }

  testWidgets('a card is not taken while another one is dragged', (
    tester,
  ) async {
    final container = await _pumpCards(tester);
    final hand = await CardInHand.take(tester, 'task0');

    final pen = await tester.startGesture(
      tester.getCenter(cardPart('task2', 'title')),
      kind: PointerDeviceKind.stylus,
      pointer: 9,
    );
    await pen.moveBy(const Offset(0, 40));
    await tester.pump();

    expect(draggedCopy, findsOneWidget);
    expect(cardsIn(tester, TaskStatus.doing), ['task0', 'task1', 'task2']);
    await pen.up();
    expect(isDragging(container), isTrue);
    await hand.drop();
    await settleDrop(tester);
  });

  testWidgets('a card that is dragged and dropped twice over another one is '
      'neither completed nor edited', (tester) async {
    final container = await _pumpCards(tester);

    for (var time = 0; time < 2; time++) {
      final hand = await CardInHand.take(tester, 'task0');
      await hand.bringOver(TaskStatus.doing, 'task1', above: 10);
      await hand.drop();
      await tester.pump(wholeFall);
      await waitForDatabase(tester);
    }

    expect(container.read(openLayerProvider), isNull);
    expect(cardsIn(tester, TaskStatus.doing), ['task0', 'task1', 'task2']);
    expect(cardsIn(tester, TaskStatus.done), isEmpty);
    await settleDrop(tester);
  }, variant: onWindows);
}
