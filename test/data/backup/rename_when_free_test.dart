import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/backup/rename_when_free.dart';

import '../../support/backup/data_folder.dart';

const String _onlyOnWindows = 'only Windows holds the name of an open file';

void main() {
  late File file;
  late String newPath;

  setUp(() {
    final folder = newDataFolder();
    file = File('${folder.path}/before')..writeAsStringSync('the data');
    newPath = '${folder.path}/after';
  });

  void expectRenamed() {
    expect(file.existsSync(), isFalse);
    expect(File(newPath).readAsStringSync(), 'the data');
  }

  /// Holds the file as another program would, until the result is called.
  Future<void> Function() holdFile() {
    final held = file.openSync();
    var isHeld = true;
    Future<void> release() async {
      if (isHeld) {
        isHeld = false;
        await held.close();
      }
    }

    addTearDown(release);
    return release;
  }

  test('changes the name of a file', () async {
    await renameWhenFree(file, newPath);

    expectRenamed();
  });

  test('takes the place of a file with that name', () async {
    File(newPath).writeAsStringSync('the old data');

    await renameWhenFree(file, newPath);

    expectRenamed();
  });

  test('does not wait for a file that is not there', () async {
    file.deleteSync();
    final waited = Stopwatch()..start();

    await expectLater(
      renameWhenFree(file, newPath),
      throwsA(isA<PathNotFoundException>()),
    );
    expect(waited.elapsed, lessThan(const Duration(seconds: 1)));
  });

  group('on Windows', skip: Platform.isWindows ? null : _onlyOnWindows, () {
    test('waits for another program to let go of the file', () async {
      final release = holdFile();
      Timer(const Duration(milliseconds: 200), release);

      await renameWhenFree(file, newPath);

      expectRenamed();
    });

    test('waits for a name that the system refuses for a while', () async {
      // A folder there gives the code 5, as an antivirus may.
      final inTheWay = Directory(newPath)..createSync();
      Timer(const Duration(milliseconds: 200), inTheWay.deleteSync);

      await renameWhenFree(file, newPath);

      expectRenamed();
    });

    test('tries again every 50 ms while a part of the file is '
        'locked', () async {
      final locked = _LockedFile(refusals: 2);
      final pauses = <Duration>[];

      await runZoned(
        () => renameWhenFree(locked, newPath),
        zoneSpecification: ZoneSpecification(
          createTimer: (_, parent, zone, duration, callback) {
            pauses.add(duration);
            return parent.createTimer(zone, Duration.zero, callback);
          },
        ),
      );

      expect(locked.newName, newPath);
      expect(pauses, List.filled(2, const Duration(milliseconds: 50)));
    });

    test('gives up after two seconds, and leaves the file there', () async {
      holdFile();
      final waited = Stopwatch()..start();

      await expectLater(
        renameWhenFree(file, newPath),
        throwsA(
          isA<FileSystemException>().having(
            (error) => error.osError?.errorCode,
            'code',
            32,
          ),
        ),
      );
      expect(
        waited.elapsed,
        allOf(
          greaterThanOrEqualTo(const Duration(milliseconds: 1900)),
          lessThan(const Duration(milliseconds: 2800)),
        ),
      );
      expect(file.existsSync(), isTrue);
    });
  });
}

/// A file that another program locked a part of, until it was asked for a new
/// name [refusals] times. No program of the tests locks a part of a file.
final class _LockedFile extends Fake implements File {
  _LockedFile({required this.refusals});

  int refusals;

  /// The name it got in the end.
  String? newName;

  @override
  Future<File> rename(String newPath) async {
    if (refusals > 0) {
      refusals--;
      throw const FileSystemException('locked', 'before', OSError('', 33));
    }
    newName = newPath;
    return this;
  }
}
