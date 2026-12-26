import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/agenda/agenda_outcome.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/tasks/task.dart';
import 'package:terminasks/domain/tasks/task_status.dart';
import 'package:terminasks/domain/views/app_view.dart';
import 'package:terminasks/ui/agenda/item/agenda_plate.dart';
import 'package:terminasks/ui/board/actions/task_actions_provider.dart';
import 'package:terminasks/ui/board/day/open_day_provider.dart';
import 'package:terminasks/ui/board/focus/new_task_focus_provider.dart';
import 'package:terminasks/ui/board/selection/selected_task_provider.dart';
import 'package:terminasks/ui/views/view_actions_provider.dart';

import '../support/fakes/watched_tasks_repository.dart';
import '../support/input/focus_task.dart';
import '../support/input/has_focus.dart';
import '../support/platform/on_windows.dart';
import '../support/pump/pump_agenda_day.dart';
import '../support/pump/pump_day.dart';
import '../support/tasks/agenda_tasks.dart';
import '../support/tasks/sample_task.dart';

final Day _lastThursday = Day(2026, 12, 17);

/// Done on the last Thursday: once it is open again, it lives in today.
final Task _done = timedTask(
  'done',
  start: 9,
  end: 10,
  day: _lastThursday,
).copyWith(status: TaskStatus.done);

/// Selects the task [_done] and reopens it, with the focus on its plate.
Future<void> _reopen(WidgetTester tester) async {
  final container = tester.container();
  container.read(selectedTaskProvider.notifier).select('done');
  await focusTask(tester, 'done');
  expect(hasFocus(tester, agendaBlock('done')), isTrue);

  await container.read(taskActionsProvider).toggle('done');
  await waitForDatabase(tester);

  final plate = tester.widget<AgendaPlate>(find.byType(AgendaPlate));
  expect(plate.outcome, AgendaOutcome.late);
}

/// The agenda with a list of tasks that a test gives when it wants, and the
/// focus on the only one there.
Future<StreamController<List<Task>>> _pumpGiven(WidgetTester tester) async {
  final lists = StreamController<List<Task>>.broadcast();
  addTearDown(lists.close);
  await pumpAgendaDay(
    tester,
    overrides: [watchedTasksRepository(answer: () => lists.stream)],
  );
  lists.add([sampleTask()]);
  await waitForDatabase(tester);
  await focusTask(tester, 't1');
  expect(hasFocus(tester, agendaBlock('t1')), isTrue);
  return lists;
}

void main() {
  testWidgets(
    'over a week that is over, the plate of a task that is open again '
    'keeps the focus, when the board had the week first',
    (tester) async {
      final container = await pumpDay(tester, tasks: [_done]);
      container.read(openDayProvider.notifier).open(_lastThursday);
      await waitForDatabase(tester);
      container.read(viewActionsProvider).show(AppView.agenda);
      await tester.pumpAndSettle();

      await _reopen(tester);

      expect(hasFocus(tester, agendaBlock('done')), isTrue);
      expect(container.read(selectedTaskProvider), 'done');
    },
    variant: onWindows,
  );

  testWidgets('and when the agenda had it first', (tester) async {
    final container = await pumpAgendaDay(
      tester,
      tasks: [_done],
      openDay: _lastThursday,
    );

    await _reopen(tester);

    expect(hasFocus(tester, agendaBlock('done')), isTrue);
    expect(container.read(selectedTaskProvider), 'done');
  }, variant: onWindows);

  testWidgets('a task that comes back does not take the focus from who got it '
      'meanwhile', (tester) async {
    final lists = await _pumpGiven(tester);
    final button = tester.container().read(newTaskFocusProvider);

    lists.add(const []);
    await waitForDatabase(tester);
    button.requestFocus();
    await tester.pump();
    lists.add([sampleTask()]);
    await waitForDatabase(tester);

    expect(agendaBlock('t1'), findsOneWidget);
    expect(FocusManager.instance.primaryFocus, button);
  }, variant: onWindows);

  testWidgets('nor when its week was left', (tester) async {
    final lists = await _pumpGiven(tester);

    lists.add(const []);
    await waitForDatabase(tester);
    for (final day in [Day(2026, 12, 31), sampleTask().day]) {
      tester.container().read(openDayProvider.notifier).open(day);
      await waitForDatabase(tester);
      lists.add([if (day == sampleTask().day) sampleTask()]);
      await waitForDatabase(tester);
    }

    expect(agendaBlock('t1'), findsOneWidget);
    expect(hasFocus(tester, agendaBlock('t1')), isFalse);
  }, variant: onWindows);
}
