import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/tasks/task_status.dart';
import 'package:terminasks/ui/board/card/task_card.dart';
import 'package:terminasks/ui/board/card/task_card_view.dart';
import 'package:terminasks/ui/board/columns/board_columns.dart';
import 'package:terminasks/ui/board/drag/card_drag_provider.dart';

import '../../../support/drag/card_in_hand.dart';
import '../../../support/motion/watch_builds.dart';
import '../../../support/pump/pump_columns.dart';
import '../../../support/pump/pump_day.dart';
import '../../../support/tasks/tasks_in_a_row.dart';

const Duration _frame = Duration(milliseconds: 16);

void main() {
  testWidgets('of 200 cards none is built again by the mouse that moves, nor '
      'by the frame that goes to another place', (tester) async {
    final container = await pumpDay(
      tester,
      tasks: tasksInARow(TaskStatus.doing, 200),
    );
    final hand = await CardInHand.take(tester, 'task0');
    await tester.pump(const Duration(seconds: 1));
    final x = tester.getCenter(columnOf(TaskStatus.doing)).dx;
    int? place() => container.read(cardDragProvider)?.place;
    await hand.bringTo(Offset(x, 420));
    await tester.pump(const Duration(seconds: 1));
    // The card that is under the mouse now says so in a frame of its own.
    await tester.pump();
    final first = place();
    final built = watchBuilds();

    for (var step = 1; step <= 5; step++) {
      await hand.bringTo(Offset(x + step, 420 + step / 5));
      await tester.pump(_frame);
    }
    expect(place(), first);
    expect(built, isNot(contains(BoardColumns)));
    expect(built, isNot(contains(TaskCard)));

    await hand.bringTo(Offset(x, 640));
    await tester.pump(_frame);
    expect(place(), isNot(first));
    expect(built, contains(BoardColumns));
    expect(built, isNot(contains(TaskCardView)));
    await hand.drop();
    await settleDrop(tester);
  });
}
