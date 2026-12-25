import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/database/app_database.dart';

import '../../support/database/sample_rows.dart';
import '../../support/database/table_rules.dart';

void main() {
  late AppDatabase database;

  setUp(() => database = AppDatabase(NativeDatabase.memory()));
  tearDown(() => database.close());

  Future<void> insert([SampleRow changes = const {}]) {
    return insertRow(database, 'routines', {...routineRow, ...changes});
  }

  test('takes a routine', () async {
    await insert();

    final row = await database.select(database.routinesTable).getSingle();
    expect(
      row,
      RoutineRow(
        id: 'routine-1',
        createdAt: savedMoment,
        updatedAt: savedMoment,
      ),
    );
  });

  testInstantColumns(insert, ['created_at', 'updated_at']);
  testEmptyColumns(insert, table: 'routines', row: routineRow);

  test('refuses the same id twice', () async {
    await insert();

    await expectLater(
      insert(),
      refusedWith('UNIQUE constraint failed: routines.id'),
    );
  });
}
