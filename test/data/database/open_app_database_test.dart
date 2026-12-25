import 'dart:async';
import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart';
import 'package:terminasks/data/database/app_database.dart';
import 'package:terminasks/data/database/open_app_database.dart';
import 'package:terminasks/data/settings/settings_repository.dart';
import 'package:terminasks/domain/settings/setting_key.dart';

void main() {
  late Directory folder;
  late File file;

  setUp(() {
    folder = Directory.systemTemp.createTempSync('terminasks-database-');
    file = File('${folder.path}/terminasks/terminasks.sqlite');
  });
  tearDown(() => folder.deleteSync(recursive: true));

  /// Opens the file and closes it when the test ends.
  AppDatabase open() {
    final database = openAppDatabase(file, now: DateTime.now);
    addTearDown(database.close);
    return database;
  }

  Future<String?> readMode(AppDatabase database) {
    return SettingsRepository(
      database,
      now: DateTime.now,
    ).read(SettingKey.mode);
  }

  /// Leaves a closed file with `mode` saved as `light`.
  Future<void> saveLightMode() async {
    final database = openAppDatabase(file, now: DateTime.now);
    await SettingsRepository(
      database,
      now: DateTime.now,
    ).write(SettingKey.mode, 'light');
    await database.close();
  }

  /// Takes the file as another program would, until the result is called.
  void Function() lockFile() {
    final other = sqlite3.open(file.path)..execute('BEGIN EXCLUSIVE');
    addTearDown(other.close);
    return () => other.execute('COMMIT');
  }

  test('creates the folder and the file', () async {
    expect(await readMode(open()), isNull);

    expect(file.existsSync(), isTrue);
  });

  test('finds the saved value after closing and opening again', () async {
    await saveLightMode();

    expect(await readMode(open()), 'light');
  });

  test('keeps the data in a single file', () async {
    final database = open();
    await SettingsRepository(
      database,
      now: DateTime.now,
    ).write(SettingKey.mode, 'light');

    expect(file.parent.listSync().map((entry) => entry.uri.pathSegments.last), [
      'terminasks.sqlite',
    ]);
  });

  test('refuses a broken file and leaves it as it was', () async {
    final random = Random(7);
    final garbage = List.generate(4096, (_) => random.nextInt(256));
    file
      ..createSync(recursive: true)
      ..writeAsBytesSync(garbage);

    final database = openAppDatabase(file, now: DateTime.now);
    await expectLater(readMode(database), throwsException);
    await database.close();

    expect(file.readAsBytesSync(), garbage);
  });

  test('gives up after two seconds on a file that stays in use', () async {
    await saveLightMode();
    final database = open();
    // Opens the database now, so that the time below holds only the wait.
    expect(await readMode(database), 'light');

    final release = lockFile();
    final waited = Stopwatch()..start();
    await expectLater(readMode(database), throwsException);
    expect(
      waited.elapsed,
      allOf(
        greaterThanOrEqualTo(const Duration(seconds: 2)),
        lessThan(const Duration(milliseconds: 2800)),
      ),
    );
    await database.close();

    release();
    expect(await readMode(open()), 'light');
  });

  test('counts the two seconds by the clock, not by the pauses', () async {
    await saveLightMode();
    final database = sqlite3.open(file.path);
    addTearDown(database.close);
    // A system may take longer than asked: here, five times as long.
    waitWhenBusy(database, pause: (duration) => sleep(duration * 5));

    lockFile();
    final waited = Stopwatch()..start();
    expect(
      () => database.select('SELECT * FROM settings'),
      throwsA(isA<SqliteException>()),
    );
    expect(waited.elapsed, lessThan(const Duration(milliseconds: 2800)));
  });

  test('waits for a file that is in use when the database opens', () async {
    await saveLightMode();
    Timer(const Duration(milliseconds: 1200), lockFile());

    expect(await readMode(open()), 'light');
  });

  test('waits for a file that is released soon, without freezing', () async {
    await saveLightMode();
    final database = open();
    // Opens the database now, so that the waits below hold only the wait.
    expect(await readMode(database), 'light');

    // The two add up to more than the limit: each one needs its own clock.
    for (var turn = 1; turn <= 2; turn++) {
      final release = lockFile();
      // It only fires if the wait leaves this isolate free.
      Timer(const Duration(milliseconds: 1200), release);

      expect(await readMode(database), 'light', reason: 'wait $turn');
    }
  });
}
