import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/database/app_database.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/ui/board/columns/board_provider.dart';
import 'package:terminasks/ui/board/day/open_day_provider.dart';

import '../support/database/fill_board.dart';
import '../support/database/screen_connection.dart';
import '../support/oracle/measured_moment.dart';
import '../support/pump/pump_day.dart';
import '../support/pump/pump_shell.dart';
import '../support/pump/pump_week.dart';
import '../support/tasks/sample_task.dart';

const int _daysInYear = 365;

/// Writes down how many rows each reading of the tasks brings, in order.
final class _TaskReadings extends QueryInterceptor {
  final List<int> rowCounts = [];

  @override
  Future<List<Map<String, Object?>>> runSelect(
    QueryExecutor executor,
    String statement,
    List<Object?> args,
  ) async {
    final rows = await super.runSelect(executor, statement, args);
    if (statement.contains('"tasks"')) {
      rowCounts.add(rows.length);
    }
    return rows;
  }
}

void main() {
  testWidgets('with 5000 tasks in a year, the app reads only the open week, '
      'once', (tester) async {
    final readings = _TaskReadings();
    final database = AppDatabase(screenConnection(interceptor: readings));
    final tasks = [
      for (var index = 0; index < 5000; index++)
        sampleTask(id: 'task$index')
            .copyWith(day: Day(2026, 1, 1).addDays(index % _daysInYear)),
    ];
    int countFrom(Day monday) =>
        tasks.where((task) => task.day.weekStart == monday).length;
    final monday = measuredDay.weekStart;
    await tester.runAsync(
      () => fillBoard(database, tasks: tasks, now: () => measuredMoment),
    );
    expect(readings.rowCounts, isEmpty);

    await pumpShell(tester, database: database);
    await waitForDatabase(tester);
    final container = tester.container();
    final openDay = container.read(openDayProvider.notifier);

    expect(countFrom(monday), inInclusiveRange(90, 100));
    expect(readings.rowCounts, [countFrom(monday)]);

    for (var index = 0; index < DateTime.daysPerWeek; index++) {
      final day = monday.addDays(index);
      openDay.open(day);
      await waitForDatabase(tester);
      expect(
        container.read(boardProvider).value?.dayCount,
        tasks.where((task) => task.day == day).length,
      );
    }
    expect(readings.rowCounts, hasLength(1));

    openDay.open(monday.addDays(-1));
    await waitForDatabase(tester);
    expect(readings.rowCounts.skip(1), [countFrom(monday.addDays(-7))]);
  });
}
