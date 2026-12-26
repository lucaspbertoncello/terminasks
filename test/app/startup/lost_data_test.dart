import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/app/startup/startup_result.dart';
import 'package:terminasks/domain/backup/backup_failure.dart';

import '../../support/backup/copies_place.dart';
import '../../support/backup/day_copies.dart';
import '../../support/backup/is_backup_failure.dart';
import '../../support/backup/titled_data.dart';
import '../../support/backup/titles_at_startup.dart';
import '../../support/fakes/recorded_errors.dart';

/// Data that are not where they were: the app opens empty, and knows whether
/// there are copies to go back to.
void main() {
  late CopiesPlace place;
  late RecordedErrors errors;

  setUp(() {
    place = CopiesPlace();
    errors = RecordedErrors();
  });

  /// Opens the data, which have to open, with nothing to report.
  Future<bool> losesData() async {
    final result = await startWith(place.database, errors: errors);
    expect(errors.all, isEmpty);
    return (result as StartupReady).hasLostData;
  }

  for (final (what, leave) in <(String, void Function(File database))>[
    ('is not there', (_) {}),
    ('is empty', (database) => database.createSync()),
  ]) {
    test('a database that $what, beside a copy, was lost', () async {
      place.leave([copyOfYesterday.fileName]);
      leave(place.database);

      expect(await losesData(), isTrue);
    });

    test('a database that $what, with no copy, is of a new computer', () async {
      leave(place.database);

      expect(await losesData(), isFalse);
    });
  }

  test('neither a folder without copies nor what is no copy counts', () async {
    place.leave(['notas.txt', '${copyOfYesterday.fileName}.parcial']);

    expect(await losesData(), isFalse);
  });

  test(
    'data that are there were not lost, whatever copies there are',
    () async {
      await saveData(place.database);
      place.leave([copyOfYesterday.fileName]);

      expect(await losesData(), isFalse);
    },
  );

  test(
    'they are lost once: the next opening has the data that began',
    () async {
      place.leave([copyOfYesterday.fileName]);
      expect(await titlesAtStartup(place.database), isEmpty);

      expect(await losesData(), isFalse);
    },
  );

  test('the empty place of a swap that was cut is no lost data', () async {
    place.leave([copyOfYesterday.fileName]);
    await saveData(place.beside('.parcial'), title: newTitle);

    final result = await startWith(place.database);

    expect((result as StartupReady).hasEndedSwap, isTrue);
    expect(result.hasLostData, isFalse);
  });

  test('a folder of the copies that cannot be read is reported, and the app '
      'opens', () async {
    final result = await IOOverrides.runZoned(
      () => startWith(place.database, errors: errors),
      createDirectory: (path) => path.endsWith('copias')
          ? _ClosedFolder(path)
          : Zone.root.run(() => Directory(path)),
    );

    expect((result as StartupReady).hasLostData, isFalse);
    expect(errors.errors, [
      isBackupFailure(BackupProblem.folder, cause: isA<FileSystemException>()),
    ]);
  });
}

/// A folder that the system does not let anybody read.
final class _ClosedFolder extends Fake implements Directory {
  _ClosedFolder(this.path);

  @override
  final String path;

  @override
  Future<bool> exists() async => true;

  @override
  Stream<FileSystemEntity> list({
    bool recursive = false,
    bool followLinks = true,
  }) {
    return Stream.error(
      FileSystemException('refused', path, const OSError('', 5)),
    );
  }
}
