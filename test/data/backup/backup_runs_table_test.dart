import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/database/app_database.dart';
import 'package:terminasks/domain/calendar/day.dart';

import '../../support/database/sample_rows.dart';
import '../../support/database/table_rules.dart';

void main() {
  late AppDatabase database;

  setUp(() => database = AppDatabase(NativeDatabase.memory()));
  tearDown(() => database.close());

  Future<void> insert([SampleRow changes = const {}]) {
    return insertRow(database, 'backup_runs', {...backupRunRow, ...changes});
  }

  test('takes a copy of the database', () async {
    await insert();

    final row = await database.select(database.backupRunsTable).getSingle();
    expect(
      row,
      BackupRunRow(
        id: 'backup-1',
        day: Day(2026, 12, 24),
        reason: 'daily',
        fileName: 'backup-1.sqlite',
        createdAt: savedMoment,
        uploadedAt: savedMoment,
      ),
    );
  });

  testDayColumns(insert, ['day']);
  testInstantColumns(insert, ['created_at', 'uploaded_at']);
  testEmptyColumns(
    insert,
    table: 'backup_runs',
    row: backupRunRow,
    optional: {'uploaded_at'},
  );

  test('takes the copy made before a migration', () async {
    await expectLater(insert({'reason': 'pre_migration'}), completes);
  });

  test('refuses another reason', () async {
    await expectLater(
      insert({'reason': 'manual'}),
      refusedByCheck("reason IN ('daily', 'pre_migration')"),
    );
  });

  test('refuses the same id twice', () async {
    await insert();

    await expectLater(
      insert(),
      refusedWith('UNIQUE constraint failed: backup_runs.id'),
    );
  });
}
