import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/backup/backup_failure.dart';

import '../../support/backup/copies_place.dart';
import '../../support/backup/copy_named.dart';
import '../../support/backup/is_backup_failure.dart';

const String _name = '2026-12-24-081200.sqlite';

void main() {
  late CopiesPlace place;

  setUp(() => place = CopiesPlace());

  /// Puts the copy [_name] in the folder, filled by [write].
  Future<void> put(Future<void> Function(File target) write) {
    return place.folder.put(copyNamed(_name), write);
  }

  test('creates the folder, and gives the name only to a whole file', () async {
    late List<String> during;
    await put((target) async {
      during = [...place.names];
      await target.writeAsString('half');
      during.addAll(place.names);
      await target.writeAsString(' and half', mode: FileMode.append);
    });

    expect(during, ['$_name.parcial']);
    expect(place.names, [_name]);
    expect(place.file(_name).readAsStringSync(), 'half and half');
  });

  test('takes the place of the copy with the same name', () async {
    place.leave([_name]);

    await put((target) => target.writeAsString('the new one'));

    expect(place.names, [_name]);
    expect(place.file(_name).readAsStringSync(), 'the new one');
  });

  test('an error of who writes goes on as it came, and leaves '
      'nothing', () async {
    for (final error in [StateError('no'), const FormatException('no')]) {
      await expectLater(
        put((target) async {
          await target.writeAsString('half');
          await File('${target.path}-journal').writeAsString('undo');
          throw error;
        }),
        throwsA(same(error)),
      );
      expect(place.names, isEmpty);
    }
  });

  test('a full disk is a BackupFailure, and leaves nothing', () async {
    const full = FileSystemException('no room', 'a', OSError('', 112));

    await expectLater(
      put((target) async {
        await target.writeAsString('half');
        throw full;
      }),
      throwsA(isBackupFailure(BackupProblem.diskFull, cause: same(full))),
    );
    expect(place.names, isEmpty);
  });

  test('a copy that failed leaves the one with its name as it was', () async {
    place.leave([_name]);

    await expectLater(
      put((target) async => throw const FormatException('no')),
      throwsFormatException,
    );

    expect(place.names, [_name]);
    expect(place.file(_name).readAsStringSync(), _name);
  });

  test('a file in the place of the folder is a problem of the '
      'folder', () async {
    File(place.copies.path).writeAsStringSync('not a folder');
    var wasAsked = false;

    await expectLater(
      put((target) async => wasAsked = true),
      throwsA(isBackupFailure(BackupProblem.folder)),
    );
    expect(wasAsked, isFalse);
  });

  test(
    'waits for another program to let go of the file',
    () async {
      await put((target) async {
        await target.writeAsString('whole');
        final held = target.openSync();
        Timer(const Duration(milliseconds: 200), held.closeSync);
      });

      expect(place.names, [_name]);
    },
    skip: Platform.isWindows
        ? null
        : 'only Windows holds the name of an open file',
  );
}
