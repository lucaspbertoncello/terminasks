import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/tasks/task_status.dart';
import 'package:terminasks/ui/board/layer/board_layer.dart';
import 'package:terminasks/ui/board/layer/task_form_target.dart';

import '../../../support/drag/card_in_hand.dart';
import '../../../support/motion/change_board.dart';
import '../../../support/pump/pump_cursor.dart';
import '../../../support/pump/pump_layers.dart';
import '../../../support/tasks/sample_task.dart';

void main() {
  for (final (layer, isHeld) in [
    (const TaskFormLayer(NewTaskTarget()), true),
    (const MonthCalendarLayer(), false),
    (const HelpLayer(), false),
    (DeleteQuestionLayer(sampleTask(id: 'task1')), false),
  ]) {
    testWidgets('the board ${isHeld ? 'holds' : 'does not hold'} what it shows '
        'under the ${layer.runtimeType}', (tester) async {
      final container = await pumpCursor(tester);
      layersOf(tester).open(layer);
      await settleLayer(tester);

      await changeBoard(tester, container, (tasks) => tasks.delete('task0'));
      await tester.pump(const Duration(seconds: 1));
      await tester.pump();

      expect(cardsIn(tester, TaskStatus.doing), [
        if (isHeld) 'task0',
        'task1',
        'task2',
      ]);
    });
  }

  testWidgets('it holds what it shows while a card is dragged, and goes to '
      'what there is once the card falls', (tester) async {
    final container = await pumpCursor(tester);
    final hand = await CardInHand.take(tester, 'task0');

    await changeBoard(tester, container, (tasks) => tasks.delete('task2'));
    await tester.pump(const Duration(seconds: 1));
    expect(cardsIn(tester, TaskStatus.doing), ['task0', 'task1', 'task2']);
    await hand.bringOver(TaskStatus.doing, 'task1', above: 5);
    await hand.drop();
    await tester.pump(fallTime);
    expect(cardsIn(tester, TaskStatus.doing), ['task1', 'task0', 'task2']);
    await settleDrop(tester);

    expect(cardsIn(tester, TaskStatus.doing), ['task1', 'task0']);
  });
}
