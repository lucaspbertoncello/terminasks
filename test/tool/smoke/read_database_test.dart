import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart';

import '../../support/backup/data_folder.dart';
import '../../support/smoke/run_python.dart';

/// What the script says of the database in [file].
String _readingOf(File file) {
  final done = runPython(['tool/smoke/read_database.py', file.path]);
  expect(done.code, 0, reason: done.error);
  return done.said;
}

void main() {
  late File file;

  setUp(() => file = File('${newDataFolder().path}/terminasks.sqlite'));

  test('tells the categories, the moment of the first and the check', () {
    sqlite3.open(file.path)
      ..execute('CREATE TABLE categories (created_at TEXT, position INTEGER)')
      ..execute("INSERT INTO categories VALUES ('later', 1), ('first', 0)")
      ..close();

    expect(_readingOf(file), '2 categories, the first of first, check ok');
  });

  test('tells why it did not read a database, and never creates it', () {
    expect(_readingOf(file), startsWith('not read: '));
    expect(file.existsSync(), isFalse);
  });
}
