import 'package:drift/drift.dart' show ApplyInterceptor;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/database/app_database.dart';
import 'package:terminasks/data/tasks/read_tasks.dart';
import 'package:terminasks/data/tasks/task_rows.dart';
import 'package:terminasks/data/tasks/tasks_repository.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/routines/routine_part.dart';
import 'package:terminasks/domain/tasks/task.dart';

import '../../support/database/oracle_store_rows.dart';
import '../../support/database/recorded_reads.dart';
import '../../support/database/sample_rows.dart';
import '../../support/database/save_parts.dart';
import '../../support/oracle/oracle_file.dart';
import '../../support/oracle/oracle_routines.dart';
import '../../support/oracle/oracle_tasks.dart';
import '../../support/routines/sample_part.dart';
import '../../support/tasks/sample_task.dart';

const int _routineCount = 30;
const int _taskCount = 5000;

/// Three parts of the routine [index]: until 20/12/2026, until 24/12/2026 and
/// from then on.
List<RoutinePart> _threeParts(int index) {
  return [
    for (final (name, sinceDay, untilDay) in [
      ('over', Day(2026, 1, 1), Day(2026, 12, 20)),
      ('ending', Day(2026, 12, 21), Day(2026, 12, 24)),
      ('current', Day(2026, 12, 25), null),
    ])
      samplePart(
        id: '$name $index',
        routineId: 'r$index',
        sinceDay: sinceDay,
        untilDay: untilDay,
      ),
  ];
}

void main() {
  final monday = Day(2026, 12, 21);
  final sunday = Day(2026, 12, 27);
  late RecordedReads reads;
  late AppDatabase database;

  setUp(() async {
    reads = RecordedReads();
    database = AppDatabase(NativeDatabase.memory().interceptWith(reads));
    addTearDown(database.close);
    await insertRow(database, 'categories', {...categoryRow, 'id': 'c1'});
  });

  group('joins to the saved tasks the days that nobody touched, as today '
      'app,', () {
    final rules = readOracleFile('routine_rules.json') as Map<String, Object?>;
    final week = oracleEntries(rules['week']).single;
    final result = [
      for (final json in oracleEntries(week['result'])) oracleTask(json),
    ];
    late TasksRepository tasks;

    setUp(() async {
      await saveOracleStore(database, (
        parts: [
          for (final json in oracleEntries(week['parts'])) oraclePart(json),
        ],
        tasks: [
          for (final json in oracleEntries(week['saved']))
            (task: oracleTask(json), isRemoved: json['removed'] == true),
        ],
      ));
      tasks = TasksRepository(database, now: () => savedMoment);
    });

    test('in a week', () async {
      expect(oracleDay(week['from']), monday);
      expect(oracleDay(week['to']), sunday);
      expect(result, hasLength(7));

      expect(
        await tasks.watchBetween(monday, sunday).first,
        unorderedEquals(result),
      );
    });

    test('in each of its days', () async {
      for (var offset = 0; offset <= monday.daysUntil(sunday); offset++) {
        final day = monday.addDays(offset);

        expect(
          await tasks.ofDay(day),
          unorderedEquals(result.where((task) => task.day == day)),
          reason: '$day',
        );
      }
    });
  });

  test('gives no second task to the day of an ordinary one that became the '
      'first of its routine', () async {
    final first = sampleTask().copyWith(routineId: () => 'r1');
    await saveOracleStore(database, (
      parts: [samplePart(sinceDay: first.day)],
      tasks: [(task: first, isRemoved: false)],
    ));

    expect(await readTasksBetween(database, first.day, first.day), [first]);
  });

  test('brings from a year only the rows of the week and the parts that cross '
      'it', () async {
    final parts = [
      for (var index = 0; index < _routineCount; index++) ..._threeParts(index),
    ];
    await saveParts(database, parts, now: () => savedMoment);
    final saved = <Task>[
      for (var index = 0; index < _taskCount; index++)
        sampleTask(id: 't$index')
            .copyWith(day: Day(2026, 1, 1).addDays(index % 365)),
    ];
    await database.batch((batch) {
      batch.insertAll(database.tasksTable, [
        for (final task in saved) newTaskRow(task, createdAt: savedMoment),
      ]);
    });
    reads.all.clear();

    final tasks = TasksRepository(database, now: () => savedMoment);
    final week = await tasks.watchBetween(monday, sunday).first;

    final ofWeek = saved.where(
      (task) => !task.day.isBefore(monday) && !task.day.isAfter(sunday),
    );
    expect(week, hasLength(ofWeek.length + _routineCount * 7));
    final [ofTasks] = [
      for (final read in reads.all)
        if (read.statement.contains('FROM "tasks"')) read.rows,
    ];
    expect(ofTasks, hasLength(ofWeek.length));
    final [ofParts] = [
      for (final read in reads.all)
        if (read.statement.contains('FROM "routine_versions"')) read.rows,
    ];
    // Two parts of each routine, with a row for each day of the week.
    expect(ofParts, hasLength(_routineCount * 2 * 7));
  });
}
