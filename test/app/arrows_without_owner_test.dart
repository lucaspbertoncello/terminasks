import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/ui/board/layer/board_layer.dart';
import 'package:terminasks/ui/board/selection/selected_task_provider.dart';

import '../support/input/has_focus.dart';
import '../support/input/press_tab.dart';
import '../support/look/today_scene.dart';
import '../support/platform/on_windows.dart';
import '../support/pump/pump_agenda_day.dart';
import '../support/pump/pump_calendar.dart';
import '../support/pump/pump_day.dart';
import '../support/pump/pump_layers.dart';
import '../support/pump/pump_task_form.dart';
import '../support/tasks/agenda_tasks.dart';

const List<LogicalKeyboardKey> _arrows = [
  LogicalKeyboardKey.arrowRight,
  LogicalKeyboardKey.arrowDown,
  LogicalKeyboardKey.arrowLeft,
  LogicalKeyboardKey.arrowUp,
];

final Day _today = Day(2026, 12, 24);

/// Shows the board of today's app, with cards behind what opens over it.
Future<void> _pumpToday(WidgetTester tester) async {
  final scene = todayScene();
  await pumpDay(
    tester,
    tasks: scene.tasks,
    categories: scene.categories,
    book: scene.book,
  );
}

/// Presses [arrow] twice: the first one could only reach the end of what is
/// open, and the second one leave it.
Future<void> _pressTwice(WidgetTester tester, LogicalKeyboardKey arrow) async {
  for (var press = 0; press < 2; press++) {
    await tester.sendKeyEvent(arrow);
    await tester.pump();
  }
}

/// Selects the [task], opens the calendar by the date, and expects that
/// no arrow takes the focus from its day, nor the selection from the task.
Future<void> _expectStillCalendar(WidgetTester tester, String task) async {
  tester.container().read(selectedTaskProvider.notifier).select(task);
  await tester.pump();
  await clickOnDate(tester);
  expect(hasFocus(tester, calendarDay(_today)), isTrue);

  for (final arrow in _arrows) {
    await _pressTwice(tester, arrow);

    final name = arrow.keyLabel;
    expect(hasFocus(tester, calendarDay(_today)), isTrue, reason: name);
    expect(tester.container().read(selectedTaskProvider), task, reason: name);
  }
  expect(calendarPanel, findsOneWidget);
}

void main() {
  testWidgets('with the calendar open over the board, no arrow leaves its '
      'day', (tester) async {
    await _pumpToday(tester);

    await _expectStillCalendar(tester, 'essay');
  }, variant: onWindows);

  testWidgets('with the calendar open over the agenda, no arrow leaves its '
      'day', (tester) async {
    await pumpAgendaDay(
      tester,
      tasks: [
        for (var hour = 8; hour < 20; hour += 2)
          timedTask('at$hour', start: hour, end: hour + 1),
      ],
    );

    await _expectStillCalendar(tester, 'at8');
  }, variant: onWindows);

  testWidgets('with the help open, no arrow takes the focus out of it', (
    tester,
  ) async {
    await _pumpToday(tester);
    layersOf(tester).open(const HelpLayer());
    await settleLayer(tester);
    final inHelp = FocusManager.instance.primaryFocus;

    for (final arrow in _arrows) {
      await _pressTwice(tester, arrow);

      expect(FocusManager.instance.primaryFocus, inHelp);
    }
    expect(helpBox, findsOneWidget);
  }, variant: onWindows);

  testWidgets('in the form, no arrow leaves a button', (tester) async {
    await _pumpToday(tester);
    await openNewTask(tester);
    final title = FocusManager.instance.primaryFocus!;
    title.previousFocus();
    await tester.pump();
    final button = FocusManager.instance.primaryFocus;
    expect(button, isNot(title));
    expect(hasFocus(tester, formPart('titleField')), isFalse);

    for (final arrow in _arrows) {
      await _pressTwice(tester, arrow);

      expect(FocusManager.instance.primaryFocus, button);
    }

    // Tab still walks.
    await pressTab(tester);
    expect(hasFocus(tester, formPart('titleField')), isTrue);
  }, variant: onWindows);
}
