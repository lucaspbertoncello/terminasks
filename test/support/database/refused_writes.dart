import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/database/app_database.dart';
import 'package:terminasks/domain/shared/write_failure/write_failure.dart';

/// Leaves [database] with no page to grow into, as on a full disk, until
/// [freeDisk]. What fits in the pages it already has still enters.
Future<void> fillDisk(AppDatabase database) async {
  final row = await database.customSelect('PRAGMA page_count').getSingle();
  final pages = row.read<int>('page_count');
  await database.customStatement('PRAGMA max_page_count = $pages');
}

/// Gives [database] room to grow again.
Future<void> freeDisk(AppDatabase database) {
  return database.customStatement('PRAGMA max_page_count = 1000000');
}

const List<String> _writes = ['INSERT', 'UPDATE', 'DELETE'];

/// Makes [database] refuse whatever would change [table], until
/// [acceptWrites].
Future<void> refuseWrites(AppDatabase database, String table) async {
  for (final write in _writes) {
    await database.customStatement(
      'CREATE TRIGGER refused_$write BEFORE $write ON $table '
      "BEGIN SELECT RAISE(ABORT, 'refused'); END",
    );
  }
}

/// Lets [database] change again the table given to [refuseWrites].
Future<void> acceptWrites(AppDatabase database) async {
  for (final write in _writes) {
    await database.customStatement('DROP TRIGGER refused_$write');
  }
}

/// Makes [database] refuse any change of the task with this [id].
Future<void> refuseChanges(AppDatabase database, String id) {
  return database.customStatement(
    'CREATE TRIGGER refusal BEFORE UPDATE ON tasks '
    "WHEN OLD.id = '$id' BEGIN SELECT RAISE(ABORT, 'refused'); END",
  );
}

/// A write that the database refused, with its own error as the cause.
Matcher isWriteFailure({required bool isDiskFull}) {
  return isA<WriteFailure>()
      .having((failure) => failure.isDiskFull, 'isDiskFull', isDiskFull)
      .having((failure) => failure.cause, 'cause', isA<SqliteException>());
}
