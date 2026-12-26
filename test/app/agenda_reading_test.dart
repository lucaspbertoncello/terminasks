import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/database/app_database.dart';
import 'package:terminasks/data/tasks/tasks_repository_provider.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/tasks/task.dart';
import 'package:terminasks/domain/tasks/task_priority.dart';
import 'package:terminasks/domain/tasks/task_status.dart';
import 'package:terminasks/domain/views/app_view.dart';
import 'package:terminasks/ui/views/initial_view_provider.dart';
import 'package:terminasks/ui/views/view_actions_provider.dart';

import '../support/database/fill_board.dart';
import '../support/database/recorded_reads.dart';
import '../support/database/screen_connection.dart';
import '../support/fakes/watched_tasks_repository.dart';
import '../support/oracle/measured_moment.dart';
import '../support/pump/pump_agenda_day.dart';
import '../support/pump/pump_day.dart';
import '../support/pump/pump_shell.dart';
import '../support/tasks/agenda_tasks.dart';
import '../support/tasks/sample_task.dart';

const int _daysInYear = 365;

final Day _monday = Day(2026, 12, 21);
final Day _lastMonday = Day(2026, 12, 14);

/// How many rows each reading of the tasks brought, in order.
List<int> _rowsOf(RecordedReads reads) {
  return [
    for (final read in reads.all)
      if (read.statement.contains('"tasks"')) read.rows.length,
  ];
}

void main() {
  testWidgets('with 5000 tasks in a year the agenda reads only the week and, '
      'over a week that is over, the one of today too', (tester) async {
    final reads = RecordedReads();
    final database = AppDatabase(screenConnection(interceptor: reads));
    final tasks = [
      for (var index = 0; index < 5000; index++)
        sampleTask(id: 'task$index').copyWith(
          day: Day(2026, 1, 1).addDays(index % _daysInYear),
          status: TaskStatus.done,
        ),
    ];
    int countFrom(Day monday) =>
        tasks.where((task) => task.day.weekStart == monday).length;
    await tester.runAsync(
      () => fillBoard(database, tasks: tasks, now: () => measuredMoment),
    );
    reads.all.clear();

    await pumpShell(
      tester,
      database: database,
      overrides: [initialViewProvider.overrideWithValue(AppView.agenda)],
    );
    await waitForDatabase(tester);
    expect(agendaPane, findsOneWidget);
    expect(_rowsOf(reads), [countFrom(_monday)]);

    await openInAgenda(tester, _lastMonday);
    expect(_rowsOf(reads), [countFrom(_monday), countFrom(_lastMonday)]);

    await openInAgenda(tester, _lastMonday.addDays(-7));
    expect(_rowsOf(reads), [
      countFrom(_monday),
      countFrom(_lastMonday),
      countFrom(_lastMonday.addDays(-7)),
    ]);
  });

  testWidgets('back on the board, the week of today is let go, and no clock is '
      'left running', (tester) async {
    final container = await pumpAgendaDay(
      tester,
      tasks: <Task>[
        timedTask(
          'lit',
          start: 14,
          end: 16,
        ).copyWith(priority: TaskPriority.extreme),
      ],
      openDay: _lastMonday,
      overrides: [watchedTasksRepository()],
    );
    final repository =
        container.read(tasksRepositoryProvider) as WatchedTasksRepository;
    expect(repository.asked, [_monday, _lastMonday]);
    expect(repository.letGo, isEmpty);

    container.read(viewActionsProvider).show(AppView.board);
    await waitForDatabase(tester);
    // A stream of the database ends in real time.
    await tester.runAsync(pumpEventQueue);
    await tester.pump();

    expect(repository.letGo, [_monday]);
  });

  testWidgets('leaving in the middle of a pop leaves nothing behind', (
    tester,
  ) async {
    final ProviderContainer container = await pumpAgendaDay(
      tester,
      tasks: [sampleTask()],
    );
    await tester.tap(agendaBlock('t1', 'box'));
    await waitForDatabase(tester);
    expect(
      tester.getRect(agendaBlock('t1', 'box')).width,
      greaterThan(const Size.square(13).width),
    );

    container.read(viewActionsProvider).show(AppView.board);
    await tester.pump();

    expect(agendaPane, findsNothing);
  });
}
