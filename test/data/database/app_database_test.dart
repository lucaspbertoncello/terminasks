import 'package:drift/native.dart';
import 'package:drift_dev/api/migrations_native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/database/app_database.dart';

import 'generated/schema.dart';

const List<String> _tables = [
  'categories',
  'note_folders',
  'notes',
  'routine_version_weekdays',
  'routine_versions',
  'routines',
  'settings',
  'tasks',
];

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

    expect(AppDatabase.version, 1);
    expect(database.schemaVersion, AppDatabase.version);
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

    expect(strictByTable.keys, unorderedEquals(_tables));
    expect(strictByTable.values, everyElement(1));
  });

  test('no column has a default in the database', () async {
    final rows = await database
        .customSelect(
          'SELECT m.name AS table_name, c.name AS column_name '
          'FROM sqlite_master AS m, pragma_table_info(m.name) AS c '
          "WHERE m.type = 'table' AND c.dflt_value IS NOT NULL",
        )
        .get();

    expect([for (final row in rows) row.data], isEmpty);
  });

  test('has the seven indexes, and only one of them is unique', () async {
    // The indexes written with CREATE INDEX, column by column.
    final rows = await database
        .customSelect(
          'SELECT i.name AS index_name, m.name AS table_name, '
          'i."unique" AS is_unique, c.name AS column_name '
          'FROM sqlite_master AS m, pragma_index_list(m.name) AS i, '
          'pragma_index_info(i.name) AS c '
          "WHERE m.type = 'table' AND i.origin = 'c' "
          'ORDER BY i.name, c.seqno',
        )
        .get();
    final columns = <String, List<String>>{};
    for (final row in rows) {
      final unique = row.read<int>('is_unique') == 1 ? ' unique' : '';
      final index =
          '${row.read<String>('index_name')} on '
          '${row.read<String>('table_name')}$unique';
      columns.putIfAbsent(index, () => []).add(row.read('column_name'));
    }

    expect(columns, {
      'notes_folder on notes': ['folder_id'],
      'routine_versions_routine_since on routine_versions': [
        'routine_id',
        'since_day',
      ],
      'tasks_category on tasks': ['category_id'],
      'tasks_day on tasks': ['day'],
      'tasks_note on tasks': ['note_id'],
      'tasks_routine_day on tasks unique': ['routine_id', 'day'],
      'tasks_status_day on tasks': ['status', 'day'],
    });
  });
}
