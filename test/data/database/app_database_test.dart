import 'package:drift/native.dart';
import 'package:drift_dev/api/migrations_native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/database/app_database.dart';

import 'generated/schema.dart';

void main() {
  late AppDatabase database;

  setUp(() => database = AppDatabase(NativeDatabase.memory()));
  tearDown(() => database.close());

  test('checks the foreign keys', () async {
    final row = await database.customSelect('PRAGMA foreign_keys').getSingle();

    expect(row.read<int>('foreign_keys'), 1);
  });

  test('a new database matches the saved schema', () async {
    await SchemaVerifier(GeneratedHelper())
        .migrateAndValidate(database, database.schemaVersion);

    expect(database.schemaVersion, 1);
  });

  test('every table is strict', () async {
    final rows = await database
        .customSelect(
          'SELECT name, strict FROM pragma_table_list '
          "WHERE schema = 'main' AND type = 'table' "
          "AND name NOT GLOB 'sqlite_*'",
        )
        .get();
    final strictByTable = {
      for (final row in rows) row.read<String>('name'): row.read<int>('strict'),
    };

    expect(strictByTable, containsPair('settings', 1));
    expect(strictByTable.values, everyElement(1));
  });
}
