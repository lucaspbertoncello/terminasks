import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/board/filter_facet.dart';
import 'package:terminasks/domain/tasks/task_status.dart';
import 'package:terminasks/ui/board/day/open_day_provider.dart';
import 'package:terminasks/ui/board/filters/board_filter_provider.dart';
import 'package:terminasks/ui/shared/title/title_text.dart';

import '../../../support/motion/change_board.dart';
import '../../../support/motion/moving_card.dart';
import '../../../support/pump/pump_cards.dart';
import '../../../support/pump/pump_day.dart';
import '../../../support/tasks/sample_task.dart';
import '../../../support/tasks/tasks_in_a_row.dart';

const Duration _instant = Duration(milliseconds: 1);
const Duration _exit = Duration(milliseconds: 200);
const Duration _room = Duration(milliseconds: 320);
const Duration _whole = Duration(seconds: 1);

/// Gives another title to the last of the three tasks of the board, and expects
/// it on its card.
Future<void> _retitleLast(
  WidgetTester tester,
  ProviderContainer container,
  String title,
) async {
  final last = tasksInARow(TaskStatus.doing, 3).last;
  await changeBoard(
    tester,
    container,
    (tasks) => tasks.save(last.copyWith(title: title)),
  );
  expect(
    find.descendant(
      of: cardPart(last.id),
      matching: find.byWidgetPredicate(
        (part) => part is TitleText && part.text == title,
      ),
    ),
    findsOneWidget,
  );
}

/// Shows two cards and a new one over them, [time] after it came.
Future<ProviderContainer> _pumpAfterNew(
  WidgetTester tester, {
  Duration time = _whole,
}) async {
  final container = await pumpDay(
    tester,
    tasks: tasksInARow(TaskStatus.doing, 2),
  );
  await changeBoard(
    tester,
    container,
    (tasks) => tasks.add(
      sampleTask(id: 'new').copyWith(status: TaskStatus.doing, position: -1),
    ),
  );
  await tester.pump(time);
  return container;
}

/// Expects the new card to be whole and in its place.
void _expectNewAtRest(WidgetTester tester) {
  expect(opacityOf(tester, 'new'), 1);
  expect(tester.getRect(cardPart('new')), slotOf(tester, 'new'));
}

void main() {
  testWidgets('another filter ends every movement', (tester) async {
    final container = await pumpDay(
      tester,
      tasks: tasksInARow(TaskStatus.doing, 4),
    );
    await changeBoard(tester, container, (tasks) => tasks.delete('task0'));
    await tester.pump(_exit + _instant);
    await changeBoard(tester, container, (tasks) => tasks.delete('task1'));
    expect(shownOf(tester, 'task3'), isNot(slotOf(tester, 'task3')));

    container
        .read(boardFilterProvider.notifier)
        .toggle(FilterFacet.status, TaskStatus.doing.code);
    await tester.pump();

    expect(cardPart('task1'), findsNothing);
    for (final id in ['task2', 'task3']) {
      expect(tester.getRect(cardPart(id)), slotOf(tester, id));
    }
  });

  testWidgets('a card that is coming in is in its place at once when the '
      'filter changes', (tester) async {
    final container = await _pumpAfterNew(tester, time: _room * 0.5);
    expect(opacityOf(tester, 'new'), lessThan(0.9));

    container
        .read(boardFilterProvider.notifier)
        .toggle(FilterFacet.status, TaskStatus.doing.code);
    await tester.pump();

    _expectNewAtRest(tester);
  });

  testWidgets('a card that is coming in goes on when another one leaves', (
    tester,
  ) async {
    final container = await _pumpAfterNew(tester, time: _room * 0.5);
    final seen = opacityOf(tester, 'new');
    expect(seen, inExclusiveRange(0, 0.9));

    await changeBoard(tester, container, (tasks) => tasks.delete('task1'));

    expect(opacityOf(tester, 'new'), seen);
  });

  testWidgets('another day has none of the cards that were leaving, also when '
      'both are empty', (tester) async {
    final container = await pumpDay(
      tester,
      tasks: tasksInARow(TaskStatus.doing, 1),
    );
    final day = container.read(openDayProvider);
    await changeBoard(tester, container, (tasks) => tasks.delete('task0'));
    expect(cardPart('task0'), findsOneWidget);

    container.read(openDayProvider.notifier).open(day.addDays(-1));
    await tester.pump();

    expect(cardPart('task0'), findsNothing);
  });

  testWidgets('an edit that takes no card to another place leaves on its way '
      'what is moving', (tester) async {
    final container = await pumpDay(
      tester,
      tasks: tasksInARow(TaskStatus.doing, 3),
    );
    final top = topOf(tester, 'task0');
    await changeBoard(tester, container, (tasks) => tasks.delete('task0'));
    await tester.pump(_exit * 0.5);
    final seen = opacityOf(tester, 'task0');
    expect(seen, inExclusiveRange(0, 1));

    await _retitleLast(tester, container, 'Podar as roseiras');
    expect(opacityOf(tester, 'task0'), seen);
    await tester.pump(_exit * 0.5 + _instant);
    expect(cardPart('task0'), findsNothing);

    await tester.pump(_room * 0.1);
    final sliding = shownOf(tester, 'task1');
    expect(sliding.top, greaterThan(slotOf(tester, 'task1').top + 1));
    await _retitleLast(tester, container, 'Colher as laranjas');
    expect(shownOf(tester, 'task1'), sliding);
    await tester.pump(_room * 0.9);
    expect(topOf(tester, 'task1'), top);
    await tester.pump(_instant);
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('a card that came in does not come in again after another day', (
    tester,
  ) async {
    final container = await _pumpAfterNew(tester);
    final day = container.read(openDayProvider);

    container.read(openDayProvider.notifier).open(day.addDays(-1));
    await waitForDatabase(tester);
    await tester.pump(_whole);
    expect(cardPart('new'), findsNothing);
    container.read(openDayProvider.notifier).open(day);
    await waitForDatabase(tester);
    // It comes in with its day, from its own height.
    expect(topOf(tester, 'new'), slotOf(tester, 'new').top);
    await tester.pump(_whole);

    _expectNewAtRest(tester);
  });

  testWidgets('a card that came in does not come in again after a filter that '
      'left it out', (tester) async {
    final container = await _pumpAfterNew(tester);
    final filter = container.read(boardFilterProvider.notifier);

    filter.search('nada disso');
    await waitForDatabase(tester);
    expect(cardPart('new'), findsNothing);
    filter.search('');
    await waitForDatabase(tester);

    _expectNewAtRest(tester);
  });
}
