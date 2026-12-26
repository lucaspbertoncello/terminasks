import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/domain/tasks/task_status.dart';
import 'package:terminasks/domain/views/app_view.dart';
import 'package:terminasks/ui/board/day/open_day_provider.dart';
import 'package:terminasks/ui/board/filters/search_focus_provider.dart';
import 'package:terminasks/ui/board/selection/selected_task_provider.dart';
import 'package:terminasks/ui/tone/tone_provider.dart';
import 'package:terminasks/ui/views/view_provider.dart';

import '../../support/input/add_mouse.dart';
import '../../support/input/click_on.dart';
import '../../support/input/cursor_of_mouse.dart';
import '../../support/input/has_focus.dart';
import '../../support/input/is_with_frame.dart';
import '../../support/input/turn_wheel.dart';
import '../../support/platform/on_windows.dart';
import '../../support/pump/pump_cards.dart';
import '../../support/pump/pump_command_line.dart';
import '../../support/pump/pump_day.dart';
import '../../support/pump/pump_layers.dart';
import '../../support/pump/pump_view_switcher.dart';
import '../../support/pump/pump_week.dart';
import '../../support/tasks/tasks_in_a_row.dart';

/// Clicks on [part] with the line open, which closes it.
Future<void> _clickThrough(WidgetTester tester, Finder part) async {
  await openCommandLine(tester);
  await clickOn(tester, part);
  await settleLayer(tester);
  expect(commandLine, findsNothing);
  expect(hintsBox, findsNothing);
}

void main() {
  testWidgets('a click on a card that the suggestions do not cover chooses it, '
      'and the focus stays there', (tester) async {
    final container = await pumpDay(
      tester,
      tasks: tasksInARow(TaskStatus.doing, 2),
    );
    await clickOn(tester, cardPart('task0', 'title'));
    await settleLayer(tester);

    await _clickThrough(tester, cardPart('task1', 'title'));

    expect(container.read(selectedTaskProvider), 'task1');
    expect(hasFocus(tester, cardPart('task1')), isTrue);
  }, variant: onWindows);

  testWidgets('a click on a suggestion does nothing to the card under it', (
    tester,
  ) async {
    final container = await pumpDay(
      tester,
      tasks: [
        ...tasksInARow(TaskStatus.doing, 1),
        for (final status in [TaskStatus.late, TaskStatus.todo])
          ...tasksInARow(status, 8, name: status.name),
      ],
    );
    await clickOn(tester, cardPart('task0', 'title'));
    await settleLayer(tester);
    await openCommandLine(tester);
    final box = tester.getRect(hintsBox);
    final covered = [
      for (final status in [TaskStatus.late, TaskStatus.todo])
        for (var index = 0; index < 8; index++)
          cardPart('${status.name}$index'),
    ].where((card) => box.contains(tester.getCenter(card)));
    expect(covered, isNotEmpty);

    await clickOn(tester, covered.first);
    await settleLayer(tester);

    expect(commandLine, findsNothing);
    expect(container.read(selectedTaskProvider), 'task0');
    // Where the person clicked there is nothing to hold it.
    expect(isWithFrame(), isTrue);
  }, variant: onWindows);

  testWidgets('a click on a button counts, once', (tester) async {
    final container = await pumpDay(tester);

    await _clickThrough(tester, find.byKey(const ValueKey('toneButton')));
    expect(container.read(toneProvider), Tone.light);

    await _clickThrough(tester, weekPart('day:2026-12-26'));
    expect(container.read(openDayProvider), Day(2026, 12, 26));

    await _clickThrough(tester, viewOption(AppView.agenda));
    expect(container.read(viewProvider), AppView.agenda);

    await _clickThrough(tester, newTaskButton);
    expect(formBox, findsOne);
  }, variant: onWindows);

  testWidgets('a click in the search leaves the focus there', (tester) async {
    final container = await pumpDay(tester);
    final search = find.byKey(const ValueKey('search'));

    await _clickThrough(tester, search);

    expect(container.read(searchFocusProvider).hasPrimaryFocus, isTrue);
  }, variant: onWindows);

  testWidgets('the wheel still scrolls a column, and the line stays open', (
    tester,
  ) async {
    await pumpDay(tester, tasks: tasksInARow(TaskStatus.doing, 20));
    await openCommandLine(tester);
    await writeText(tester, 'nova');
    final card = tester.element(cardPart('task0'));
    final column = Scrollable.of(card).position;

    await turnWheel(
      tester,
      tester.getCenter(cardPart('task1')),
      const Offset(0, 120),
    );

    expect(column.pixels, 120);
    expect(hasFocus(tester, commandLine), isTrue);
    expect(commandText(tester).text, 'nova');
  }, variant: onWindows);

  testWidgets('the mouse finds the board beside the suggestions, and not under '
      'them', (tester) async {
    await pumpDay(tester, tasks: tasksInARow(TaskStatus.doing, 1));
    await openCommandLine(tester);
    final mouse = await addMouse(tester);

    await mouse.moveTo(tester.getCenter(cardPart('task0')));
    await tester.pump();
    expect(cursorOfMouse(), SystemMouseCursors.grab);

    await mouse.moveTo(tester.getCenter(hintsBox));
    await tester.pump();
    expect(cursorOfMouse(), SystemMouseCursors.basic);
  }, variant: onWindows);
}
