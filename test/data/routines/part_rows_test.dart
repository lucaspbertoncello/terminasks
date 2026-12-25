import 'package:drift/drift.dart'
    show ApplyInterceptor, QueryExecutor, QueryInterceptor;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/database/app_database.dart';
import 'package:terminasks/data/routines/part_rows.dart';
import 'package:terminasks/data/routines/routines_repository.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/routines/change/routine_change.dart';
import 'package:terminasks/domain/routines/routine_part.dart';
import 'package:terminasks/domain/routines/weekdays.dart';

import '../../support/database/sample_rows.dart';
import '../../support/routines/sample_part.dart';

void main() {
  late _Reads reads;
  late AppDatabase database;
  late RoutinesRepository routines;

  setUp(() async {
    reads = _Reads();
    database = AppDatabase(NativeDatabase.memory().interceptWith(reads));
    addTearDown(database.close);
    await insertRow(database, 'categories', {...categoryRow, 'id': 'c1'});
    routines = RoutinesRepository(database, now: () => savedMoment);
  });

  test('brings only the parts that cross the days that were asked, both ends '
      'included', () async {
    final parts = [
      for (final (id, sinceDay, untilDay) in [
        ('a: ends the day before', Day(2026, 12, 1), Day(2026, 12, 20)),
        ('b: ends on the first', Day(2026, 12, 1), Day(2026, 12, 21)),
        ('c: goes from before to after', Day(2026, 12, 1), Day(2026, 12, 31)),
        ('d: has no end', Day(2026, 12, 1), null),
        ('e: is inside', Day(2026, 12, 23), Day(2026, 12, 24)),
        ('f: starts on the last', Day(2026, 12, 27), null),
        ('g: starts the day after', Day(2026, 12, 28), null),
      ])
        samplePart(
          id: id,
          routineId: id,
          sinceDay: sinceDay,
          untilDay: untilDay,
        ),
    ];
    for (final part in parts) {
      await routines.apply(
        RoutineChange(routineId: part.routineId, parts: [part]),
      );
    }

    final week = (first: Day(2026, 12, 21), last: Day(2026, 12, 27));
    expect(await readParts(database, within: week), parts.sublist(1, 6));
  });

  // With a second one, a change between the two would give a part with no
  // weekday, or with the ones of another moment.
  group('reads the parts and their weekdays in a single SELECT', () {
    final parts = [
      samplePart(untilDay: Day(2026, 12, 19)),
      samplePart(id: 'p2', sinceDay: Day(2026, 12, 20)),
    ];

    setUp(() async {
      await routines.apply(RoutineChange(routineId: 'r1', parts: parts));
      reads.statements.clear();
    });

    test('when asked once', () async {
      expect(await readParts(database), parts);
      expect(reads.statements, hasLength(1));
    });

    test('for each list of who watches', () async {
      final seen = <List<RoutinePart>>[];
      final subscription = watchEveryPart(database).listen(seen.add);
      addTearDown(subscription.cancel);
      await pumpEventQueue();
      expect(seen, [parts]);
      expect(reads.statements, hasLength(1));

      // Written straight to the table: saving a change reads the parts too.
      final weekends = database.delete(
        database.routineVersionWeekdaysTable,
      )..where((row) => row.weekday.isIn([DateTime.saturday, DateTime.sunday]));
      await weekends.go();
      await pumpEventQueue();
      expect(seen, hasLength(2));
      expect([
        for (final part in seen.last) part.content.weekdays,
      ], everyElement(Weekdays.workdays));
      expect(reads.statements, hasLength(2));
    });
  });
}

/// Keeps every `SELECT` that reaches the database.
class _Reads extends QueryInterceptor {
  final List<String> statements = [];

  @override
  Future<List<Map<String, Object?>>> runSelect(
    QueryExecutor executor,
    String statement,
    List<Object?> args,
  ) {
    statements.add(statement);
    return super.runSelect(executor, statement, args);
  }
}
