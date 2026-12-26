import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart';
import 'package:terminasks/app/startup/load_startup.dart';
import 'package:terminasks/app/startup/startup_result.dart';
import 'package:terminasks/data/database/app_database.dart';
import 'package:terminasks/data/database/database_cause.dart';
import 'package:terminasks/data/database/newer_database_exception.dart';
import 'package:terminasks/data/logs/error_entry.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/tasks/task.dart';

import '../../support/database/refused_writes.dart';
import '../../support/database/startup_file.dart';
import '../../support/fakes/recorded_errors.dart';
import '../../support/oracle/measured_moment.dart';
import '../../support/tasks/sample_task.dart';

void main() {
  late StartupFile file;

  setUp(() => file = StartupFile());

  test('data that opens has nothing to report', () async {
    await file.addTasks([_late()]);

    expect((await file.loadReady()).movedCount, 1);
    expect(file.errors.all, isEmpty);
  });

  test('why the data did not open is reported, with its stack', () async {
    file.file.writeAsBytesSync(List.filled(4096, 7));

    expect(await file.load(), isA<StartupFailed>());

    final (error, stack) = file.errors.all.single;
    expect(databaseCause(error), isA<SqliteException>());
    expect(stack.toString(), contains('package:terminasks/'));
  });

  test('a file of a newer version of the app is told, and left as it '
      'was', () async {
    await file.addTasks([_late()]);
    sqlite3.open(file.file.path)
      ..userVersion = AppDatabase.version + 1
      ..close();
    final bytes = file.file.readAsBytesSync();

    final failed = await file.load() as StartupFailed;

    expect(failed.reason, 'o arquivo é de uma versão mais nova do app');
    expect(
      databaseCause(file.errors.errors.single),
      isA<NewerDatabaseException>(),
    );
    expect(file.file.readAsBytesSync(), bytes);
    expect(file.file.parent.listSync(), hasLength(1));
    // On Windows, only a file that nobody holds can be deleted.
    file.file.deleteSync();
  });

  test('not even finding the folder is reported', () async {
    final errors = RecordedErrors();
    final missing = StateError('APPDATA is not set');

    await loadStartup(
      databaseFile: () => throw missing,
      now: () => measuredMoment,
      report: errors.report,
    );

    expect(errors.errors, [same(missing)]);
  });

  test('a turn of the day that the database refused is reported, and the app '
      'opens', () async {
    await file.addTasks([_late()]);
    file.holdWith(['BEGIN IMMEDIATE']);

    final ready = await file.loadReady();

    expect(ready.rolloverFailure, isWriteFailure(isDiskFull: false));
    final (error, stack) = file.errors.all.single;
    expect(error, same(ready.rolloverFailure));
    // The longest way from the library to the app: drift opens a transaction.
    expect(errorEntry(error, stack), contains('startup/load_startup.dart'));
  });
}

Task _late() {
  final yesterday = Day(2026, 12, 23);
  return sampleTask().copyWith(day: yesterday, dueDay: yesterday);
}
