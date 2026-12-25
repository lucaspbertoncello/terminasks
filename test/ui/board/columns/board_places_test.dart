import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/tasks/task_status.dart';
import 'package:terminasks/ui/board/actions/task_actions_provider.dart';
import 'package:terminasks/ui/shared/motion/motion_places.dart';

import '../../../support/pump/pump_cards.dart';
import '../../../support/pump/pump_columns.dart';
import '../../../support/pump/pump_day.dart';
import '../../../support/tasks/tasks_in_a_row.dart';

MotionPlacesState _places(WidgetTester tester) {
  return tester.state<MotionPlacesState>(find.byType(MotionPlaces));
}

Rect _columnOf(WidgetTester tester, String code) {
  return tester.getRect(find.byKey(ValueKey('column:$code')));
}

void main() {
  testWidgets('each card, each column and what is seen of its list have a '
      'place, also in an empty column', (tester) async {
    await pumpDay(tester, tasks: tasksInARow(TaskStatus.todo, 30));

    final places = _places(tester);
    for (final id in ['task0', 'task29']) {
      expect(places.slotOf('card:$id'), tester.getRect(cardPart(id)));
    }
    for (final code in ['todo', 'doing']) {
      final column = _columnOf(tester, code);
      expect(places.slotOf('column:$code'), column);
      expect(
        places.slotOf('list:$code'),
        // Inside the border.
        Rect.fromLTRB(
          column.left + 13,
          column.top + 21,
          column.right - 5,
          column.bottom - 9,
        ),
      );
    }
    expect(places.slotOf('column:late'), isNull);
  });

  testWidgets('the place of a card goes along when its column and the board '
      'scroll', (tester) async {
    await pumpDay(
      tester,
      physicalSize: const Size(980, 640),
      tasks: [
        ...tasksInARow(TaskStatus.todo, 30),
        ...tasksInARow(TaskStatus.late, 1, name: 'late'),
      ],
    );
    final places = _places(tester);
    final before = places.slotOf('card:task2')!;
    final list = places.slotOf('list:todo')!;
    final column = Scrollable.of(tester.element(cardPart('task2')));

    column.position.jumpTo(40);
    Scrollable.of(column.context).position.jumpTo(30);
    await tester.pump();

    expect(places.slotOf('card:task2'), before.translate(-30, -40));
    expect(places.slotOf('list:todo'), list.translate(-30, 0));
  });

  for (final (from, to) in [
    (TaskStatus.todo, TaskStatus.done),
    (TaskStatus.doing, TaskStatus.todo),
  ]) {
    testWidgets('a card that goes from ${from.code} to ${to.code} keeps its '
        'name', (tester) async {
      final container = await pumpDay(tester, tasks: tasksInARow(from, 1));

      final move = container.read(taskActionsProvider).move('task0', to);
      await waitForDatabase(tester);
      await move;

      final place = _places(tester).slotOf('card:task0')!;
      expect(place, tester.getRect(cardPart('task0')));
      expect(
        place.expandToInclude(_columnOf(tester, to.code)),
        _columnOf(tester, to.code),
      );
      await tester.pump(const Duration(seconds: 4));
    });
  }

  testWidgets('what is above the columns covers them from the first to the '
      'last, and goes sideways with them', (tester) async {
    const above = ValueKey('above');
    await pumpBoardColumns(
      tester,
      testBoard(testColumns(), above: const SizedBox(key: above)),
      physicalSize: const Size(980, 393),
    );
    Rect columns() =>
        _columnOf(tester, 'late').expandToInclude(_columnOf(tester, 'done'));
    expect(tester.getRect(find.byKey(above)), columns());

    final column = Scrollable.of(tester.element(cardPart('essay')));
    Scrollable.of(column.context).position.jumpTo(50);
    await tester.pump();

    expect(columns().left, 16 - 50);
    expect(tester.getRect(find.byKey(above)), columns());
  });
}
