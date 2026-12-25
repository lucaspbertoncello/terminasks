import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/database/app_database.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/routines/routine_part.dart';
import 'package:terminasks/domain/routines/weekdays.dart';
import 'package:terminasks/ui/board/columns/board_provider.dart';
import 'package:terminasks/ui/board/day/open_day_provider.dart';

import '../../support/database/fill_board.dart';
import '../../support/database/recorded_reads.dart';
import '../../support/database/screen_connection.dart';
import '../../support/oracle/measured_moment.dart';
import '../../support/pump/pump_day.dart';
import '../../support/pump/pump_shell.dart';
import '../../support/pump/pump_week.dart';
import '../../support/routines/sample_part.dart';
import '../../support/routines/water_category.dart';
import '../../support/tasks/sample_task.dart';

const int _routines = 30;
const int _daysInYear = 365;

/// A year of a routine from Monday to Friday, in three parts: only the last one
/// is in the week that opens.
List<RoutinePart> _yearOf(int routine) {
  return [
    for (final (index, (since, until)) in [
      (Day(2026, 1, 1), Day(2026, 6, 30)),
      (Day(2026, 7, 1), Day(2026, 11, 30)),
      (Day(2026, 12, 1), null),
    ].indexed)
      samplePart(
        id: 'p$routine-$index',
        routineId: 'r$routine',
        sinceDay: since,
        untilDay: until,
        weekdays: Weekdays.workdays,
      ),
  ];
}

void main() {
  testWidgets('with 30 routines and 5000 tasks in a year, the app reads the '
      'open week and every part once, and nothing from day to day', (
    tester,
  ) async {
    final reads = RecordedReads();
    final database = AppDatabase(screenConnection(interceptor: reads));
    final tasks = [
      for (var index = 0; index < 5000; index++)
        sampleTask(id: 'task$index')
            .copyWith(day: Day(2026, 1, 1).addDays(index % _daysInYear)),
    ];
    await tester.runAsync(
      () => fillBoard(
        database,
        tasks: tasks,
        parts: [
          for (var routine = 0; routine < _routines; routine++)
            ..._yearOf(routine),
        ],
        categories: [waterCategory],
        now: () => measuredMoment,
      ),
    );
    reads.all.clear();
    List<int> rowsOf(String table) => [
      for (final (:statement, :rows) in reads.all)
        if (statement.contains('"$table"')) rows.length,
    ];

    await pumpShell(tester, database: database);
    await waitForDatabase(tester);

    final monday = measuredDay.weekStart;
    final ofWeek = tasks.where((task) => task.day.weekStart == monday).length;
    expect(ofWeek, inInclusiveRange(90, 100));
    expect(rowsOf('tasks'), [ofWeek]);
    // One row for each day of the week of each part.
    expect(rowsOf('routine_versions'), unorderedEquals([450, 150]));

    final container = tester.container();
    final afterOpening = reads.all.length;
    for (var index = 0; index < DateTime.daysPerWeek; index++) {
      final day = monday.addDays(index);
      container.read(openDayProvider.notifier).open(day);
      await waitForDatabase(tester);
      final ordinary = tasks.where((task) => task.day == day).length;
      expect(
        container.read(boardProvider).value?.dayCount,
        ordinary + (day.weekday <= DateTime.friday ? _routines : 0),
        reason: '$day',
      );
    }
    expect(reads.all, hasLength(afterOpening));
  });
}
