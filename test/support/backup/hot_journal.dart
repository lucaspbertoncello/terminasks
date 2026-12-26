import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart';

import 'data_folder.dart';
import 'titled_data.dart';

/// Enough for the change not to fit in the memory that SQLite is given below.
const int _tasks = 500;

/// Where SQLite keeps what it may have to undo in [file].
File journalBeside(File file) => File('${file.path}-journal');

/// Leaves in [file], and in its journal, a database of the app as the computer
/// leaves it when it turns off in the middle of a change of every title.
///
/// Every task was called [oldTitle], and only the journal says so.
Future<void> leaveHotJournal(File file) async {
  final changing = File('${newDataFolder().path}/changing.sqlite');
  await saveData(changing, count: _tasks);
  // With no room in the memory, what changed goes to the file before the end.
  // In a small change it would not, and SQLite would ignore the journal.
  final database = sqlite3.open(changing.path)
    ..execute('PRAGMA cache_size = 1')
    ..execute('BEGIN')
    ..execute("UPDATE tasks SET title = 'no meio'");
  try {
    changing.copySync(file.path);
    journalBeside(changing).copySync(journalBeside(file).path);
  } finally {
    database
      ..execute('ROLLBACK')
      ..close();
  }
  _expectPair(file);
}

/// Proves that [file] only has its titles with the journal it has.
void _expectPair(File file) {
  final alone = File('${newDataFolder().path}/alone.sqlite');
  file.copySync(alone.path);
  expect(_titlesOrNone(alone), isNot({oldTitle}), reason: 'with no journal');

  file.copySync(alone.path);
  journalBeside(file).copySync(journalBeside(alone).path);
  expect(_titlesOrNone(alone), {oldTitle}, reason: 'with the journal');
}

/// The titles in [file], or null when it is so broken that it does not open.
Set<String>? _titlesOrNone(File file) {
  try {
    return titlesIn(file);
  } on SqliteException {
    return null;
  }
}
