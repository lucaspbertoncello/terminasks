import 'dart:io';

import 'package:drift/native.dart';
import 'package:sqlite3/sqlite3.dart';
import 'package:terminasks/data/database/app_database.dart';

import '../database/sample_rows.dart';

/// The title of every task in the data that a restore takes out of its way.
const String oldTitle = 'antes';

/// The title of every task in the copy that a restore puts in its place.
const String newTitle = 'depois';

/// Leaves in [file] a closed database of the app, with [count] tasks that are
/// all called [title].
Future<void> saveData(
  File file, {
  String title = oldTitle,
  int count = 1,
}) async {
  final database = AppDatabase(NativeDatabase(file));
  try {
    await database.transaction(() async {
      for (var index = 0; index < count; index++) {
        await insertRow(database, 'tasks', {
          ...taskRow,
          'id': 'task-$index',
          'title': title,
          'category_id': null,
          'note_id': null,
        });
      }
    });
  } finally {
    await database.close();
  }
}

/// The titles of the tasks in [file], each one once. As any other program that
/// opens it, this undoes what its journal has to undo.
Set<String> titlesIn(File file) {
  final database = sqlite3.open(file.path, mode: OpenMode.readWrite);
  try {
    return {
      for (final row in database.select('SELECT title FROM tasks'))
        '${row['title']}',
    };
  } finally {
    database.close();
  }
}
