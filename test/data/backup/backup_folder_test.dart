import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/backup/backup_failure.dart';

import '../../support/backup/copies_place.dart';
import '../../support/backup/copy_named.dart';
import '../../support/backup/is_backup_failure.dart';

const String _today = '2026-12-24-081200.sqlite';
const String _yesterday = '2026-12-23-081200.sqlite';
const String _beforeRestore = '2026-12-23-094000-antes-de-restaurar.sqlite';

void main() {
  late CopiesPlace place;

  setUp(() => place = CopiesPlace());

  group('the list', () {
    test('is empty without the folder, which is not created', () async {
      expect(await place.folder.list(), isEmpty);
      expect(place.copies.existsSync(), isFalse);
    });

    test('has the copies of both kinds, the newest first', () async {
      place.leave([_yesterday, _today, _beforeRestore]);

      expect((await place.folder.list()).map((copy) => copy.fileName), [
        _today,
        _beforeRestore,
        _yesterday,
      ]);
    });

    test('ignores another name, and a folder with the name of a '
        'copy', () async {
      place.leave([_today, 'fotos.zip', '$_today.parcial', '$_today-journal']);
      Directory('${place.copies.path}/$_yesterday').createSync();

      expect(await place.folder.list(), [copyNamed(_today)]);
    });
  });

  test('the file of a copy is in the folder beside the database', () {
    final file = place.folder.fileOf(copyNamed(_today));

    expect(file.parent.parent.path, place.database.parent.path);
    expect(file.uri.pathSegments.reversed.take(2), [_today, 'copias']);
  });

  group('a new copy', () {
    final moment = DateTime(2026, 12, 24, 8, 12);

    test('has the name of its moment, and creates nothing', () async {
      final copy = await place.folder.newCopy(moment);

      expect(copy.fileName, _today);
      expect(place.copies.existsSync(), isFalse);
    });

    test('takes the first second with no file', () async {
      place.leave([
        _today,
        '2026-12-24-081201.sqlite',
        '2026-12-24-081203.sqlite',
      ]);

      final copy = await place.folder.newCopy(moment);

      expect(copy.fileName, '2026-12-24-081202.sqlite');
    });

    test('of before a restore only looks at the ones of its kind', () async {
      place.leave([_today, '2026-12-24-081200-antes-de-restaurar.sqlite']);

      final copy = await place.folder.newCopy(moment, isBeforeRestore: true);

      expect(copy.fileName, '2026-12-24-081201-antes-de-restaurar.sqlite');
    });
  });

  test('a folder that does not let itself be read is a problem of the '
      'folder', () async {
    const refused = FileSystemException('refused', 'copias', OSError('', 5));

    await IOOverrides.runZoned(
      () => expectLater(
        place.folder.list(),
        throwsA(isBackupFailure(BackupProblem.folder, cause: same(refused))),
      ),
      createDirectory: (path) => _ClosedFolder(path, refused),
    );
  });
}

/// A folder that is there and refuses to say what it has.
final class _ClosedFolder extends Fake implements Directory {
  _ClosedFolder(this.path, this._refusal);

  @override
  final String path;

  final FileSystemException _refusal;

  @override
  Future<bool> exists() async => true;

  @override
  Stream<FileSystemEntity> list({
    bool recursive = false,
    bool followLinks = true,
  }) => Stream.error(_refusal);
}
