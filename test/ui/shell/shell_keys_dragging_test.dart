import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/tasks/task_status.dart';
import 'package:terminasks/ui/board/day/open_day_provider.dart';
import 'package:terminasks/ui/board/filters/search_focus_provider.dart';
import 'package:terminasks/ui/board/focus/card_focus_provider.dart';
import 'package:terminasks/ui/board/layer/board_layer.dart';
import 'package:terminasks/ui/board/layer/open_layer_provider.dart';
import 'package:terminasks/ui/board/selection/selected_task_provider.dart';

import '../../support/drag/card_in_hand.dart';
import '../../support/input/press_character.dart';
import '../../support/platform/on_windows.dart';
import '../../support/pump/pump_cursor.dart';
import '../../support/pump/pump_day.dart';
import '../../support/pump/pump_deletion.dart';
import '../../support/pump/pump_layers.dart';

void main() {
  testWidgets('while a card is dragged the keys of the board do nothing, for '
      'nobody, until it is back', (tester) async {
    final container = await pumpCursor(tester);
    final hand = await CardInHand.take(tester, 'task1');

    for (final character in ['j', 'x', 'n', 'd', ']', '?', '/', 'f', ':']) {
      final wasTaken = await pressCharacter(tester, character);
      expect(wasTaken, isTrue, reason: character);
    }
    await settleLayer(tester);

    expect(container.read(selectedTaskProvider), 'task1');
    expect(container.read(openLayerProvider), isNull);
    expect(container.read(openDayProvider), Day(2026, 12, 24));
    expect(cardsIn(tester, TaskStatus.doing), ['task0', 'task1', 'task2']);

    await hand.bringOver(TaskStatus.doing, 'task2', above: -5);
    await hand.drop();
    await pressCharacter(tester, ']');
    await settleDrop(tester);
    expect(container.read(openDayProvider), Day(2026, 12, 24));
    await pressCharacter(tester, ']');
    await settleLayer(tester);
    expect(container.read(openDayProvider), Day(2026, 12, 25));
  }, variant: onWindows);

  for (final (name, key) in [
    ('an arrow', LogicalKeyboardKey.arrowDown),
    ('Tab', LogicalKeyboardKey.tab),
  ]) {
    testWidgets('$name, also held, takes neither the focus nor the selection '
        'from the card in the hand', (tester) async {
      final container = await pumpCursor(tester);
      final hand = await CardInHand.take(tester, 'task1');
      // Not its box nor its button, which the first Tab would reach.
      final card = container.read(cardFocusProvider('task1'));
      expect(card.hasPrimaryFocus, isTrue);

      expect(await tester.sendKeyDownEvent(key), isTrue);
      await tester.pump();
      expect(card.hasPrimaryFocus, isTrue);
      expect(await tester.sendKeyRepeatEvent(key), isTrue);
      await tester.pump();

      expect(card.hasPrimaryFocus, isTrue);
      expect(container.read(selectedTaskProvider), 'task1');
      await tester.sendKeyUpEvent(key);
      await hand.drop();
      await settleDrop(tester);
    }, variant: onWindows);
  }

  testWidgets('a shortcut and what is written in a field are still for who '
      'they are for', (tester) async {
    final container = await pumpCursor(tester);
    final hand = await CardInHand.take(tester, 'task1');

    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    expect(await tester.sendKeyEvent(LogicalKeyboardKey.tab), isFalse);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    container.read(searchFocusProvider).requestFocus();
    await tester.pump();
    expect(await pressCharacter(tester, 'j'), isFalse);

    await hand.drop();
    await settleDrop(tester);
  }, variant: onWindows);

  testWidgets('the question of whether to delete a task is not answered with '
      'a card in the hand', (tester) async {
    final container = await askToDelete(tester, 'task1');
    final hand = await CardInHand.take(tester, 'task1');

    for (final character in ['s', 'j']) {
      await pressCharacter(tester, character);
    }
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await waitForDatabase(tester);

    expect(container.read(openLayerProvider), isA<DeleteQuestionLayer>());
    expect(cardsIn(tester, TaskStatus.doing), ['task0', 'task1', 'task2']);
    await hand.drop();
    await settleDrop(tester);
    await pressCharacter(tester, 's');
    await waitForDatabase(tester);
    await settleDrop(tester);
    expect(cardsIn(tester, TaskStatus.doing), ['task0', 'task2']);
  }, variant: onWindows);

  testWidgets('a key held since before the drag goes on doing nothing', (
    tester,
  ) async {
    final container = await pumpCursor(tester);
    const key = LogicalKeyboardKey.bracketRight;
    await tester.sendKeyDownEvent(key, character: ']');
    await settleLayer(tester);
    container.read(openDayProvider.notifier).open(Day(2026, 12, 24));
    await settleLayer(tester);
    final hand = await CardInHand.take(tester, 'task1');

    await tester.sendKeyRepeatEvent(key, character: ']');
    await tester.pump();

    expect(container.read(openDayProvider), Day(2026, 12, 24));
    await tester.sendKeyUpEvent(key);
    await hand.drop();
    await settleDrop(tester);
  }, variant: onWindows);
}
