import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart';
import 'package:terminasks/app/startup/load_startup.dart';
import 'package:terminasks/app/startup/startup_result.dart';
import 'package:terminasks/data/database/open_app_database.dart';
import 'package:terminasks/data/settings/settings_repository.dart';
import 'package:terminasks/domain/settings/setting_key.dart';
import 'package:terminasks/domain/settings/tone.dart';

import '../../support/fakes/recorded_errors.dart';

final DateTime _now = DateTime.utc(2026, 12, 24, 17, 36);

void main() {
  late Directory folder;
  late File file;
  late RecordedErrors errors;

  setUp(() {
    errors = RecordedErrors();
    folder = Directory.systemTemp.createTempSync('terminasks-startup-');
    file = File('${folder.path}/terminasks/terminasks.sqlite');
  });
  tearDown(() => folder.deleteSync(recursive: true));

  Future<StartupResult> load() {
    return loadStartup(
      databaseFile: () => file,
      now: () => _now,
      report: errors.report,
    );
  }

  /// Loads a file that opens, and closes the database when the test ends.
  Future<StartupReady> loadReady() async {
    final ready = await load() as StartupReady;
    addTearDown(ready.database.close);
    return ready;
  }

  /// Loads a file that does not open.
  Future<StartupFailed> loadFailed() async => await load() as StartupFailed;

  /// Leaves a closed file with [mode] saved.
  Future<void> saveMode(String mode) async {
    final database = openAppDatabase(file, now: () => _now);
    await SettingsRepository(
      database,
      now: () => _now,
    ).write(SettingKey.mode, mode);
    await database.close();
  }

  test('a new file starts in the dark', () async {
    final ready = await loadReady();

    expect(ready.look.tone, Tone.dark);
    expect(ready.look.unknownTone, isNull);
    expect(file.existsSync(), isTrue);
  });

  test('the copies are the ones beside the database, open or not', () async {
    expect((await loadReady()).backups.database.path, file.path);

    file = File('${folder.path}/broken.sqlite')
      ..writeAsBytesSync(List.filled(4096, 7));
    expect((await loadFailed()).backups?.database.path, file.path);
  });

  test('the saved tone comes back, with the database still open', () async {
    await saveMode('light');

    final ready = await loadReady();

    expect(ready.look.tone, Tone.light);
    expect(ready.look.unknownTone, isNull);
    final settings = SettingsRepository(ready.database, now: () => _now);
    expect(await settings.read(SettingKey.mode), 'light');
  });

  test('an unknown tone starts in the dark and is told', () async {
    await saveMode('sepia');

    final ready = await loadReady();

    expect(ready.look.tone, Tone.dark);
    expect(ready.look.unknownTone, 'sepia');
  });

  test('a broken file is told, kept as it was and let go', () async {
    final garbage = List.generate(4096, (index) => index * 7 % 256);
    file
      ..createSync(recursive: true)
      ..writeAsBytesSync(garbage);

    final failed = await loadFailed();

    expect(failed.location, file.path);
    expect(
      failed.reason,
      'o arquivo está estragado ou não é um banco do terminasks',
    );
    expect(file.readAsBytesSync(), garbage);
    // On Windows, only a file that nobody holds can be deleted.
    file.deleteSync();
  });

  test('a folder that does not open is told', () async {
    // A plain file, where the folder of the app would be.
    File(file.parent.path).createSync();

    final failed = await loadFailed();

    expect(failed.location, file.path);
    expect(failed.reason, 'não consegui abrir a pasta ou o arquivo');
  });

  test('a file in use while the tables are created is told and let go, and '
      'opens when it is free', () async {
    file.createSync(recursive: true);
    final other = sqlite3.open(file.path)..execute('BEGIN IMMEDIATE');
    addTearDown(other.close);

    final waited = Stopwatch()..start();
    final failed = await loadFailed();

    expect(failed.location, file.path);
    expect(failed.reason, 'outro programa está usando o arquivo');
    // The whole failure, closing the database included, fits in one wait of
    // 2 s.
    expect(waited.elapsed, lessThan(const Duration(milliseconds: 3800)));

    other.close();
    // A result that is not ready stops the test here.
    expect((await loadReady()).look.tone, Tone.dark);
  });

  test('with no path there is no location, nor copies', () async {
    final result = await loadStartup(
      databaseFile: () => throw StateError('APPDATA is not set'),
      now: () => _now,
      report: errors.report,
    );

    final failed = result as StartupFailed;
    expect(failed.location, isNull);
    expect(failed.backups, isNull);
    expect(failed.reason, 'erro inesperado: Bad state: APPDATA is not set');
  });

  test('an error that is not an exception is told, and the file let go', () async {
    // The tables of someone else: the value that is missing breaks the reading.
    file.createSync(recursive: true);
    sqlite3.open(file.path)
      ..execute('CREATE TABLE settings (key TEXT, value TEXT, updated_at TEXT)')
      ..execute("INSERT INTO settings (key) VALUES ('mode')")
      ..userVersion = 1
      ..close();

    final failed = await loadFailed();

    expect(failed.location, file.path);
    expect(failed.reason, startsWith('erro inesperado: '));
    file.deleteSync();
  });

  test('a database that does not even close is told', () async {
    file = _BrokenFile();

    // Drift also throws the same error where nobody waits for it.
    final result = await runZonedGuarded(load, (_, _) {});

    final failed = result as StartupFailed;
    expect(failed.location, 'nowhere');
    expect(failed.reason, 'erro inesperado: Bad state: no disk');
  });
}

/// A file that breaks the database before it exists: opening it fails, and
/// closing it fails too.
final class _BrokenFile extends Fake implements File {
  @override
  String get path => 'nowhere';

  @override
  Directory get parent => Directory(path);

  @override
  Future<bool> exists() async => false;

  @override
  File get absolute => throw StateError('no disk');
}
