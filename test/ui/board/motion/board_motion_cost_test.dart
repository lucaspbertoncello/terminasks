import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/tasks/task_status.dart';
import 'package:terminasks/ui/board/card/task_card.dart';
import 'package:terminasks/ui/board/card/task_card_view.dart';
import 'package:terminasks/ui/board/columns/place_names.dart';
import 'package:terminasks/ui/shared/motion/motion_place.dart';

import '../../../support/motion/change_board.dart';
import '../../../support/motion/moving_card.dart';
import '../../../support/pump/pump_cards.dart';
import '../../../support/pump/pump_day.dart';
import '../../../support/tasks/sample_task.dart';
import '../../../support/tasks/tasks_in_a_row.dart';

const Duration _frame = Duration(milliseconds: 40);
const int _count = 200;

void main() {
  testWidgets('200 cards that make room for another one are not built again on '
      'their way, and only their places are painted', (tester) async {
    final container = await pumpDay(
      tester,
      tasks: tasksInARow(TaskStatus.doing, _count),
    );
    await changeBoard(
      tester,
      container,
      (tasks) => tasks.add(
        sampleTask(id: 'new').copyWith(status: TaskStatus.doing, position: -1),
      ),
    );
    final before = topOf(tester, 'task199');
    final built = <Type>{};
    final painted = <RenderObject>[];
    debugOnRebuildDirtyWidget = (element, _) =>
        built.add(element.widget.runtimeType);
    debugOnProfilePaint = painted.add;

    // Past the wait of the new card, which is seen by then.
    for (var frame = 0; frame < 6; frame++) {
      await tester.pump(_frame);
    }
    debugOnRebuildDirtyWidget = null;
    debugOnProfilePaint = null;

    expect(topOf(tester, 'task199'), greaterThan(before + 50));
    expect(opacityOf(tester, 'new'), greaterThan(0));
    expect(built, isNot(contains(TaskCardView)));
    expect(built, isNot(contains(TaskCard)));
    final cards = tester.renderObjectList(find.byType(TaskCard)).toSet();
    expect(cards, hasLength(_count + 1));
    final names = {
      for (var card = 0; card < _count; card++) placeOfCard('task$card'),
    };
    final places = tester
        .renderObjectList(
          find.byWidgetPredicate(
            (widget) => widget is MotionPlace && names.contains(widget.name),
          ),
        )
        .toSet();
    expect(places, hasLength(_count));
    expect(painted, containsAll(places));
    // Once, when it begins to be seen.
    expect(painted.where(cards.contains), [
      tester.renderObject(cardPart('new')),
    ]);
  });
}
