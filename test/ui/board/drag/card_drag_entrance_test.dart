import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/tasks/task_status.dart';

import '../../../support/drag/card_in_hand.dart';
import '../../../support/motion/change_board.dart';
import '../../../support/motion/moving_card.dart';
import '../../../support/pump/pump_cursor.dart';
import '../../../support/tasks/sample_task.dart';

void main() {
  testWidgets('a card that came to the board does not come in again when it is '
      'dropped in another column', (tester) async {
    final container = await pumpCursor(tester);
    await changeBoard(
      tester,
      container,
      (tasks) => tasks.add(sampleTask(id: 'new')),
    );
    await tester.pump(const Duration(seconds: 1));
    final hand = await CardInHand.take(tester, 'new');
    await hand.bringTo(const Offset(1600, 500));

    await hand.drop();
    await tester.pump(wholeFall);

    expect(cardsIn(tester, TaskStatus.done), contains('new'));
    expect(opacityOf(tester, 'new'), 1);
    expect(shownOf(tester, 'new'), slotOf(tester, 'new'));
    await settleDrop(tester);
  });
}
