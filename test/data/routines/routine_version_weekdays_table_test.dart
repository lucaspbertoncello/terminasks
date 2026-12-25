import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/database/app_database.dart';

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
      'routine_versions': routineVersionRow,
    });
  });
  tearDown(() => database.close());

  Future<void> insert([SampleRow changes = const {}]) {
    final row = {...routineVersionWeekdayRow, ...changes};
    return insertRow(database, 'routine_version_weekdays', row);
  }

  test('takes a weekday of a part', () async {
    await insert();

    final table = database.routineVersionWeekdaysTable;
    expect(
      await database.select(table).getSingle(),
      const RoutineVersionWeekdayRow(routineVersionId: 'version-1', weekday: 1),
    );
  });

  testEmptyColumns(
    insert,
    table: 'routine_version_weekdays',
    row: routineVersionWeekdayRow,
  );

  test('takes every weekday of the same part, from 1 to 7', () async {
    for (var weekday = 1; weekday <= 7; weekday++) {
      await insert({'weekday': weekday});
    }

    expect(await rowsOf(database, 'routine_version_weekdays'), hasLength(7));
  });

  for (final weekday in [0, 8]) {
    test('refuses the weekday $weekday', () async {
      await expectLater(
        insert({'weekday': weekday}),
        refusedByCheck('weekday BETWEEN 1 AND 7'),
      );
    });
  }

  test('takes the same weekday in another part', () async {
    final other = {...routineVersionRow, 'id': 'version-2'};
    await insertRow(database, 'routine_versions', other);
    await insert();

    await expectLater(insert({'routine_version_id': 'version-2'}), completes);
  });

  test('refuses the same weekday twice in a part', () async {
    await insert();

    await expectLater(
      insert(),
      refusedWith(
        'UNIQUE constraint failed: '
        'routine_version_weekdays.routine_version_id, '
        'routine_version_weekdays.weekday',
      ),
    );
  });

  test('refuses a part that does not exist', () async {
    await expectLater(
      insert({'routine_version_id': 'missing'}),
      refusedWith(foreignKeyFailed),
    );
  });

  test('goes away with its part', () async {
    await insert();

    await database.customStatement('DELETE FROM routine_versions');

    expect(await rowsOf(database, 'routine_version_weekdays'), isEmpty);
  });
}
