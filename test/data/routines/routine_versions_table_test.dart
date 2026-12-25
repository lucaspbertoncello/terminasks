import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/database/app_database.dart';
import 'package:terminasks/domain/calendar/clock_time.dart';
import 'package:terminasks/domain/calendar/day.dart';

import '../../support/database/sample_rows.dart';
import '../../support/database/table_rules.dart';

void main() {
  late AppDatabase database;

  setUp(() async {
    database = AppDatabase(NativeDatabase.memory());
    await insertRows(database, {
      'categories': categoryRow,
      'note_folders': noteFolderRow,
      'notes': noteRow,
      'routines': routineRow,
    });
  });
  tearDown(() => database.close());

  Future<void> insert([SampleRow changes = const {}]) {
    final row = {...routineVersionRow, ...changes};
    return insertRow(database, 'routine_versions', row);
  }

  test('takes a part of a routine', () async {
    await insert();

    final table = database.routineVersionsTable;
    expect(
      await database.select(table).getSingle(),
      RoutineVersionRow(
        id: 'version-1',
        routineId: 'routine-1',
        sinceDay: Day(2026, 12, 24),
        untilDay: Day(2026, 12, 31),
        title: 'water the plants',
        description: 'the two pots',
        categoryId: 'category-1',
        priority: 2,
        noteId: 'note-1',
        noTime: false,
        startTime: ClockTime(9, 0),
        endTime: ClockTime(10, 0),
        createdAt: savedMoment,
        updatedAt: savedMoment,
      ),
    );
  });

  testDayColumns(insert, ['since_day', 'until_day']);
  testTimeColumns(insert, ['start_time', 'end_time']);
  testInstantColumns(insert, ['created_at', 'updated_at']);
  testEmptyColumns(
    insert,
    table: 'routine_versions',
    row: routineVersionRow,
    optional: {'until_day', 'category_id', 'note_id'},
  );
  testContentRules(insert);

  test('takes a part that ends on the day it starts', () async {
    await expectLater(insert({'until_day': '2026-12-24'}), completes);
  });

  test('refuses a part that ends before it starts', () async {
    await expectLater(
      insert({'until_day': '2026-12-23'}),
      refusedByCheck('until_day >= since_day'),
    );
  });

  for (final end in ['09:00', '08:59']) {
    test('refuses an end at $end for a start at 09:00', () async {
      await expectLater(
        insert({'end_time': end}),
        refusedByCheck('start_time < end_time'),
      );
    });
  }

  test('refuses a no_time that is not 0 or 1', () async {
    await expectLater(
      insert({'no_time': 2}),
      // The check that drift writes for a boolean goes by the column name.
      refusedByCheck('no_time'),
    );
  });

  for (final column in ['routine_id', 'category_id', 'note_id']) {
    test('refuses a $column that does not exist', () async {
      await expectLater(
        insert({column: 'missing'}),
        refusedWith(foreignKeyFailed),
      );
    });
  }

  test('goes away with its routine', () async {
    await insert();

    await database.customStatement('DELETE FROM routines');

    expect(await rowsOf(database, 'routine_versions'), isEmpty);
  });

  final optionalTargets = {'categories': 'category_id', 'notes': 'note_id'};
  for (final MapEntry(key: target, value: column) in optionalTargets.entries) {
    test('loses its $column when the row in $target is deleted', () async {
      await insert();

      await database.customStatement('DELETE FROM $target');

      final rows = await rowsOf(database, 'routine_versions');
      expect(rows.single[column], isNull);
    });
  }

  test('refuses the same id twice', () async {
    await insert();

    await expectLater(
      insert(),
      refusedWith('UNIQUE constraint failed: routine_versions.id'),
    );
  });
}
