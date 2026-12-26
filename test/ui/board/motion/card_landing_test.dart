import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/tasks/task_status.dart';
import 'package:terminasks/ui/board/filters/search_focus_provider.dart';
import 'package:terminasks/ui/board/focus/card_focus_provider.dart';
import 'package:terminasks/ui/board/layer/board_layer.dart';
import 'package:terminasks/ui/board/layer/open_layer_provider.dart';
import 'package:terminasks/ui/board/layer/task_form_target.dart';
import 'package:terminasks/ui/board/selection/selected_task_provider.dart';
import 'package:terminasks/ui/status_bar/status_message_provider.dart';

import '../../../support/cursor/drawn_cursor.dart';
import '../../../support/cursor/framed_card.dart';
import '../../../support/input/click_on.dart';
import '../../../support/input/has_focus.dart';
import '../../../support/input/press_tab.dart';
import '../../../support/motion/box_scale_of.dart';
import '../../../support/motion/flying_cards.dart';
import '../../../support/motion/moving_card.dart';
import '../../../support/motion/reduce_motion.dart';
import '../../../support/pump/pump_cards.dart';
import '../../../support/pump/pump_day.dart';
import '../../../support/tasks/tasks_in_a_row.dart';

extension on ProviderContainer {
  String? get selected => read(selectedTaskProvider);

  void select(String? id) {
    final selection = read(selectedTaskProvider.notifier);
    id == null ? selection.clear() : selection.select(id);
  }
}

/// Sends `task0` to a column that is scrolled past its top, where it lands, and
/// gives how that column is scrolled.
Future<(ProviderContainer, ScrollPosition)> _flyOutOfSight(
  WidgetTester tester,
) async {
  final container = await pumpDay(
    tester,
    tasks: [
      ...tasksInARow(TaskStatus.todo, 2),
      ...tasksInARow(TaskStatus.doing, 30, name: 'doing'),
    ],
  );
  final scroll = Scrollable.of(tester.element(cardPart('doing3'))).position
    ..jumpTo(400);
  await tester.pump();
  await clickOn(tester, cardPart('task0', 'move'));
  await waitForDatabase(tester);
  return (container, scroll);
}

void main() {
  testWidgets('a card that lands is selected and gets the focus, and its '
      'column does not scroll', (tester) async {
    final (container, scroll) = await _flyOutOfSight(tester);
    container.select(null);
    await tester.pump(const Duration(milliseconds: 100));
    expect(container.selected, isNull);
    await tester.pump(wholeFlight);
    await tester.pump();

    expect(container.selected, 'task0');
    expect(hasFocus(tester, cardPart('task0')), isTrue);
    expect(scroll.pixels, 400);
    expect(container.read(statusMessageProvider), isNull);
    expectAllLanded(tester, container);
  });

  testWidgets('nor does it when the keyboard took the focus to another card '
      'during the flight', (tester) async {
    final (container, scroll) = await _flyOutOfSight(tester);
    await pressTab(tester);
    container.read(cardFocusProvider('task1')).requestFocus();
    // The Tab may have scrolled it.
    scroll.jumpTo(400);
    await tester.pump();
    expect(hasFocus(tester, cardPart('task1')), isTrue);
    expect(flyingCopy('task0'), findsOneWidget);

    await tester.pump(wholeFlight);
    await tester.pump();

    expect(hasFocus(tester, cardPart('task0')), isTrue);
    expect(scroll.pixels, 400);
  });

  testWidgets('the cursor is in the new place of the card during the flight', (
    tester,
  ) async {
    final container = await pumpDay(
      tester,
      tasks: tasksInARow(TaskStatus.todo, 2),
    );

    await clickOn(tester, cardPart('task0', 'box'));
    await waitForDatabase(tester);
    await tester.pump(const Duration(milliseconds: 201));

    expect(flyingCopy('task0'), findsOneWidget);
    expect(container.selected, 'task0');
    expect(
      drawnCursor(tester)?.border,
      rectMoreOrLessEquals(slotOf(tester, 'task0').inflate(cursorGap)),
    );
  });

  testWidgets('a card that lands under the form takes neither the selection '
      'nor the focus', (tester) async {
    final container = await pumpDay(
      tester,
      tasks: tasksInARow(TaskStatus.todo, 2),
    );
    await clickOn(tester, cardPart('task0', 'box'));
    await waitForDatabase(tester);
    container
      ..select('task1')
      ..read(openLayerProvider.notifier)
          .open(const TaskFormLayer(NewTaskTarget()));

    await tester.pump(wholeFlight);
    await tester.pump();

    expect(container.selected, 'task1');
    expect(hasFocus(tester, cardPart('task0')), isFalse);
    expectAllLanded(tester, container);
  });

  testWidgets('nor does it when the person is writing', (tester) async {
    final container = await pumpDay(
      tester,
      tasks: tasksInARow(TaskStatus.todo, 2),
    );
    await clickOn(tester, cardPart('task0', 'box'));
    await waitForDatabase(tester);
    container
      ..select('task1')
      ..read(searchFocusProvider).requestFocus();
    await tester.pump();

    await tester.pump(wholeFlight);
    await tester.pump();

    expect(container.selected, 'task1');
    expect(container.read(searchFocusProvider).hasFocus, isTrue);
    expectAllLanded(tester, container);
  });

  testWidgets('with motion reduced, the card is in its place at once, with the '
      'selection and the focus', (tester) async {
    reduceMotion(tester);
    final container = await pumpDay(
      tester,
      tasks: tasksInARow(TaskStatus.todo, 2),
    );
    final place = tester.getRect(cardPart('task0'));

    await clickOn(tester, cardPart('task1', 'box'));
    await waitForDatabase(tester);

    expect(flyingCopy('task1'), findsNothing);
    expect(tester.getRect(cardPart('task0')), place);
    expect(boxScaleOf(tester, 'task1'), 1);
    expect(container.selected, 'task1');
    expect(hasFocus(tester, cardPart('task1')), isTrue);
    expect(tester.hasRunningAnimations, isFalse);
    expectAllLanded(tester, container);
  });
}
