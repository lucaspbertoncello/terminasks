import 'package:terminasks/data/database/app_database.dart';

/// A row of a table, by column name, with each value in the form it is saved.
typedef SampleRow = Map<String, Object?>;

/// When the sample rows were saved, as the database keeps it.
const String savedAt = '2026-12-24T17:36:00.000Z';

/// [savedAt] as the app reads it.
final DateTime savedMoment = DateTime.utc(2026, 12, 24, 17, 36);

/// A few minutes after [savedAt], as the database keeps it.
const String savedLater = '2026-12-24T17:40:00.000Z';

/// [savedLater] as the app reads it.
final DateTime laterMoment = DateTime.utc(2026, 12, 24, 17, 40);

/// A valid category.
const SampleRow categoryRow = {
  'id': 'category-1',
  'name': 'garden',
  'name_key': 'garden',
  'color': 'green',
  'position': 0,
  'created_at': savedAt,
  'updated_at': savedAt,
};

/// A valid folder of notes.
const SampleRow noteFolderRow = {
  'id': 'folder-1',
  'name': 'recipes',
  'created_at': savedAt,
  'updated_at': savedAt,
};

/// A valid note, inside [noteFolderRow].
const SampleRow noteRow = {
  'id': 'note-1',
  'folder_id': 'folder-1',
  'title': 'bread',
  'body': 'flour and water',
  'created_at': savedAt,
  'updated_at': savedAt,
};

/// A valid routine.
const SampleRow routineRow = {
  'id': 'routine-1',
  'created_at': savedAt,
  'updated_at': savedAt,
};

/// A valid part of [routineRow], with [categoryRow] and [noteRow].
const SampleRow routineVersionRow = {
  'id': 'version-1',
  'routine_id': 'routine-1',
  'since_day': '2026-12-24',
  'until_day': '2026-12-31',
  'title': 'water the plants',
  'description': 'the two pots',
  'category_id': 'category-1',
  'priority': 2,
  'note_id': 'note-1',
  'no_time': 0,
  'start_time': '09:00',
  'end_time': '10:00',
  'created_at': savedAt,
  'updated_at': savedAt,
};

/// A valid weekday of [routineVersionRow].
const SampleRow routineVersionWeekdayRow = {
  'routine_version_id': 'version-1',
  'weekday': 1,
};

/// A valid common task, with [categoryRow] and [noteRow].
const SampleRow taskRow = {
  'id': 'task-1',
  'title': 'buy seeds',
  'description': 'basil and mint',
  'day': '2026-12-24',
  'due_day': '2026-12-26',
  'no_time': 0,
  'start_time': '09:00',
  'end_time': '10:00',
  'status': 'todo',
  'priority': 2,
  'position': 1.5,
  'category_id': 'category-1',
  'note_id': 'note-1',
  'late_from_day': '2026-12-23',
  'done_on_day': null,
  'routine_id': null,
  'removed': 0,
  'created_at': savedAt,
  'updated_at': savedAt,
};

/// A valid copy of the database.
const SampleRow backupRunRow = {
  'id': 'backup-1',
  'day': '2026-12-24',
  'reason': 'daily',
  'file_name': 'backup-1.sqlite',
  'created_at': savedAt,
  'uploaded_at': savedAt,
};

/// Inserts [row] into [table] as it is, past the types of the app.
Future<void> insertRow(AppDatabase database, String table, SampleRow row) {
  final columns = row.keys.join(', ');
  final marks = List.filled(row.length, '?').join(', ');
  return database.customStatement(
    'INSERT INTO $table ($columns) VALUES ($marks)',
    [...row.values],
  );
}

/// Inserts each row of [rows] into the table of its key, in order.
Future<void> insertRows(
  AppDatabase database,
  Map<String, SampleRow> rows,
) async {
  for (final MapEntry(key: table, value: row) in rows.entries) {
    await insertRow(database, table, row);
  }
}

/// Every row of [table], by column name.
Future<List<SampleRow>> rowsOf(AppDatabase database, String table) async {
  final rows = await database.customSelect('SELECT * FROM $table').get();
  return [for (final row in rows) row.data];
}

/// The row of [table] with this [id].
Future<SampleRow> rowOf(AppDatabase database, String table, String id) async {
  final rows = await rowsOf(database, table);
  return rows.singleWhere((row) => row['id'] == id);
}
