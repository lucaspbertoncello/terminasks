import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/tasks/task_status.dart';
import 'package:terminasks/ui/board/card/task_card_view.dart';
import 'package:terminasks/ui/board/columns/column_heading.dart';
import 'package:terminasks/ui/board/motion/flight_path.dart';

import '../../../support/input/click_on.dart';
import '../../../support/motion/flying_cards.dart';
import '../../../support/motion/moving_card.dart';
import '../../../support/pump/pump_board.dart';
import '../../../support/pump/pump_cards.dart';
import '../../../support/pump/pump_columns.dart';
import '../../../support/pump/pump_day.dart';
import '../../../support/tasks/tasks_in_a_row.dart';

const Duration _instant = Duration(milliseconds: 1);
const Duration _frame = Duration(milliseconds: 16);
const Duration _late = Duration(milliseconds: 10);

int _countOf(WidgetTester tester, TaskStatus status) {
  final heading = find.descendant(
    of: columnOf(status),
    matching: find.byType(ColumnHeading),
  );
  return tester.widget<ColumnHeading>(heading).count;
}

/// Where the center of the copy that flies from [from] to [to] is seen, when
/// [progress] of its time is gone.
Offset _centerAt(Rect from, Rect to, double progress) {
  final pose = flightPose(from.topLeft, to.topLeft, progress);
  return (pose.at & to.size).center;
}

void main() {
  testWidgets('completing a task takes a copy of its card from where it was '
      'seen to the top of the last column, where the card already is', (
    tester,
  ) async {
    final container = await pumpBoard(tester, 'board');
    final from = tester.getRect(cardPart('essay'));
    final (todo, done) = (
      _countOf(tester, TaskStatus.todo),
      _countOf(tester, TaskStatus.done),
    );
    final below = topOf(tester, 'budget');

    await clickOn(tester, cardPart('essay', 'box'));
    await waitForDatabase(tester);

    final to = slotOf(tester, 'essay');
    expect(to.topLeft, const Offset(1457, 264));
    expect(isVeiled(tester, cardPart('essay')), isTrue);
    expect(_countOf(tester, TaskStatus.todo), todo - 1);
    expect(_countOf(tester, TaskStatus.done), done + 1);
    expect(copyOf(tester, 'essay').topLeft, from.topLeft);
    expect(copyOf(tester, 'essay').size, to.size);
    expect(
      find.descendant(of: flyingCopy('essay'), matching: find.text('[x]')),
      findsOneWidget,
    );
    expect(topOf(tester, 'budget'), closeTo(below, 0.001));
    expect(slotOf(tester, 'budget').top, lessThan(below - 50));

    final time = flightDuration((from.topLeft - to.topLeft).distance);
    await tester.pump(time * 0.5);
    expect(
      tester.getCenter(flyingCopy('essay')),
      offsetMoreOrLessEquals(_centerAt(from, to, 0.5), epsilon: 0.05),
    );
    expect(
      tester.getRect(flyingCopy('essay')).width,
      moreOrLessEquals(to.width * 1.02, epsilon: 0.01),
    );
    expect(topOf(tester, 'budget'), lessThan(below));

    await tester.pump(time * 0.5 - _late);
    final last = 1 - _late.inMicroseconds / time.inMicroseconds;
    expect(
      tester.getCenter(flyingCopy('essay')),
      offsetMoreOrLessEquals(_centerAt(from, to, last), epsilon: 0.05),
    );
    expect(isVeiled(tester, cardPart('essay')), isTrue);

    await tester.pump(_late + _instant);
    expect(flyingCopy('essay'), findsNothing);
    expect(tester.getRect(cardPart('essay')), to);
    expectAllLanded(tester, container);
  });

  testWidgets('the copy leaves from where a card that slides is seen', (
    tester,
  ) async {
    await pumpBoard(tester, 'board');
    await clickOn(tester, cardPart('essay', 'box'));
    await waitForDatabase(tester);
    await tester.pump(const Duration(milliseconds: 40));
    final seen = shownOf(tester, 'budget');
    expect(seen.top, greaterThan(slotOf(tester, 'budget').top + 1));

    await clickOn(tester, cardPart('budget', 'box'));
    await waitForDatabase(tester);

    expect(
      copyOf(tester, 'budget').topLeft,
      offsetMoreOrLessEquals(seen.topLeft),
    );
  });

  testWidgets('it lands in the right place when its column scrolls meanwhile', (
    tester,
  ) async {
    final container = await pumpDay(
      tester,
      tasks: [
        ...tasksInARow(TaskStatus.doing, 1),
        ...tasksInARow(TaskStatus.done, 30, name: 'done'),
      ],
    );
    await clickOn(tester, cardPart('task0', 'box'));
    await waitForDatabase(tester);
    final (from, to) = (copyOf(tester, 'task0'), slotOf(tester, 'task0'));
    final time = flightDuration((from.topLeft - to.topLeft).distance);
    await tester.pump(time * 0.5);

    Scrollable.of(tester.element(cardPart('done3'))).position.jumpTo(40);
    await tester.pump();
    final scrolled = to.translate(0, -40);
    expect(slotOf(tester, 'task0'), scrolled);
    expect(
      tester.getCenter(flyingCopy('task0')),
      offsetMoreOrLessEquals(_centerAt(from, scrolled, 0.5), epsilon: 0.05),
    );

    await tester.pump(time * 0.5 - _instant);
    expect(
      copyOf(tester, 'task0').topLeft,
      offsetMoreOrLessEquals(scrolled.topLeft, epsilon: 0.1),
    );
    await tester.pump(_instant);
    expect(tester.getRect(cardPart('task0')), scrolled);
    expectAllLanded(tester, container);
  });

  testWidgets('it has the size and the button of the place that it goes to', (
    tester,
  ) async {
    // Without the late column, the others are wider than 356 px.
    await pumpDay(
      tester,
      tasks: tasksInARow(TaskStatus.late, 1),
      physicalSize: const Size(1300, 900),
    );
    final before = tester.getSize(cardPart('task0')).width;

    await clickOn(tester, cardPart('task0', 'move'));
    await waitForDatabase(tester);

    final to = slotOf(tester, 'task0');
    expect(to.width, greaterThan(before + 50));
    expect(copyOf(tester, 'task0').size, to.size);
    final copy = find.descendant(
      of: flyingCopy('task0'),
      matching: find.byType(Text),
    );
    final card = find.descendant(
      of: cardPart('task0'),
      matching: find.byType(Text),
    );
    expect(
      [for (final text in tester.widgetList<Text>(copy)) text.data],
      [for (final text in tester.widgetList<Text>(card)) text.data],
    );
  });

  testWidgets('no card is built again on the way', (tester) async {
    await pumpDay(tester, tasks: tasksInARow(TaskStatus.doing, 4));
    await clickOn(tester, cardPart('task0', 'box'));
    await waitForDatabase(tester);
    await tester.pump(_frame);
    await tester.pump(_frame);
    final before = copyOf(tester, 'task0');
    final built = <Type>{};
    debugOnRebuildDirtyWidget = (element, _) =>
        built.add(element.widget.runtimeType);

    for (var frame = 0; frame < 10; frame++) {
      await tester.pump(_frame);
    }
    debugOnRebuildDirtyWidget = null;

    expect(copyOf(tester, 'task0').left, greaterThan(before.left + 5));
    expect(built, isNot(contains(TaskCardView)));
  });
}
