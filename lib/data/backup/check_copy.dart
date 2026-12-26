import 'dart:io';
import 'dart:isolate';

import 'package:sqlite3/sqlite3.dart';
import 'package:terminasks/data/backup/restore_problem_of.dart';
import 'package:terminasks/data/database/app_database.dart';
import 'package:terminasks/domain/backup/restore_failure.dart';

/// The version of the first database that the app ever saved.
const int _firstVersion = 1;

/// What SQLite answers for a file with nothing wrong.
const String _whole = 'ok';

/// What keeps [file] from being a database of this app, or null when nothing
/// does.
///
/// It opens the file to write in it: a copy may have a journal to undo, and
/// that is done here. It runs in another isolate, because reading a whole file
/// would freeze the screen.
Future<RestoreProblem?> checkCopy(File file) {
  final path = file.path;
  return Isolate.run(() => _problemAt(path));
}

RestoreProblem? _problemAt(String path) {
  try {
    final database = sqlite3.open(path, mode: OpenMode.readWrite);
    try {
      return _problemOf(database);
    } finally {
      database.close();
    }
  } on SqliteException catch (error) {
    return restoreProblemOf(error);
  }
}

RestoreProblem? _problemOf(Database database) {
  final answer = database.select('PRAGMA quick_check(1)').first.columnAt(0);
  if (answer != _whole || !_hasTasks(database)) {
    return RestoreProblem.damaged;
  }
  return switch (database.userVersion) {
    < _firstVersion => RestoreProblem.damaged,
    > AppDatabase.version => RestoreProblem.newer,
    _ => null,
  };
}

bool _hasTasks(Database database) {
  return database
      .select(
        "SELECT 1 FROM sqlite_schema WHERE type = 'table' AND name = 'tasks'",
      )
      .isNotEmpty;
}
