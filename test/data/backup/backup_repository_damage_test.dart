import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart';
import 'package:terminasks/data/database/app_database.dart';
import 'package:terminasks/data/database/open_app_database.dart';
import 'package:terminasks/domain/backup/backup_failure.dart';
import 'package:terminasks/domain/backup/restore_failure.dart';

import '../../support/backup/copies_place.dart';
import '../../support/backup/is_backup_failure.dart';
import '../../support/backup/is_restore_failure.dart';
import '../../support/backup/make_copy.dart';
import '../../support/database/sample_rows.dart';

const String _title = 'buy seeds';

void main() {
  late CopiesPlace place;

  setUp(() => place = CopiesPlace());

  /// Opens a database with one task, until the test ends, after [damage] was
  /// done to its file.
  Future<AppDatabase> openAfter(void Function(File file) damage) async {
    final whole = openAppDatabase(place.database, now: () => savedMoment);
    await insertRow(whole, 'tasks', {
      ...taskRow,
      'title': _title,
      'category_id': null,
      'note_id': null,
    });
    await whole.close();
    damage(place.database);
    final database = openAppDatabase(place.database, now: () => savedMoment);
    addTearDown(database.close);
    return database;
  }

  test('a broken database gives no copy, and says that it is '
      'damaged', () async {
    final database = await openAfter((file) => _breakTable(file, 'settings'));

    await expectLater(
      makeCopy(database, place.folder),
      throwsA(
        isBackupFailure(BackupProblem.damaged, cause: isA<SqliteException>()),
      ),
    );
    expect(place.names, isEmpty);
  });

  test('says that it is damaged also when it breaks on looking for '
      'data', () async {
    final database = await openAfter((file) => _breakTable(file, 'tasks'));

    await expectLater(
      makeCopy(database, place.folder),
      throwsA(
        isBackupFailure(BackupProblem.damaged, cause: isA<SqliteException>()),
      ),
    );
    expect(place.copies.existsSync(), isFalse);
  });

  test('a lost title gives no copy either: SQLite copies it without a '
      'word', () async {
    final database = await openAfter((file) => _erase(file, _title));

    await expectLater(
      makeCopy(database, place.folder),
      throwsA(
        isBackupFailure(
          BackupProblem.damaged,
          cause: isRestoreFailure(RestoreProblem.damaged, cause: isNull),
        ),
      ),
    );
    expect(place.names, isEmpty);
  });
}

/// Writes over the first page of [table], in the closed [file]. SQLite only
/// finds it out when it reads that table.
void _breakTable(File file, String table) {
  final database = sqlite3.open(file.path);
  final pageSize = database.select('PRAGMA page_size').single.values.single;
  final root = database
      .select('SELECT rootpage FROM sqlite_master WHERE name = ?', [table])
      .single
      .values
      .single;
  database.close();
  if (pageSize is! int || root is! int) {
    throw StateError('SQLite did not say where $table is.');
  }
  file.openSync(mode: FileMode.append)
    ..setPositionSync((root - 1) * pageSize)
    ..writeFromSync(List.filled(pageSize, 0xFF))
    ..closeSync();
}

/// Puts zeros in the place of [text], in the closed [file], as a power cut may
/// leave them.
void _erase(File file, String text) {
  final bytes = file.readAsBytesSync();
  final start = latin1.decode(bytes).indexOf(text);
  if (start < 0) {
    throw StateError('"$text" is not in the file.');
  }
  bytes.fillRange(start, start + text.length, 0);
  file.writeAsBytesSync(bytes);
}
