import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/database/app_database.dart';
import 'package:terminasks/data/settings/settings_repository.dart';
import 'package:terminasks/domain/settings/setting_key.dart';

import '../../support/database/refused_writes.dart';

void main() {
  late AppDatabase database;
  late DateTime now;
  late SettingsRepository settings;

  setUp(() {
    database = AppDatabase(NativeDatabase.memory());
    now = DateTime.utc(2026, 12, 24, 17, 36);
    settings = SettingsRepository(database, now: () => now);
  });
  tearDown(() => database.close());

  test('reads null for a key that was never saved', () async {
    expect(await settings.read(SettingKey.mode), isNull);
  });

  test('reads the value of its own key', () async {
    await database.customStatement(
      'INSERT INTO settings (key, value, updated_at) VALUES (?, ?, ?)',
      ['another', 'other', '2026-12-24T17:36:00.000Z'],
    );
    await settings.write(SettingKey.mode, 'light');

    expect(await settings.read(SettingKey.mode), 'light');
  });

  test('saving again replaces the value and the instant', () async {
    await settings.write(SettingKey.mode, 'light');
    now = DateTime.utc(2026, 12, 24, 17, 40).toLocal();
    await settings.write(SettingKey.mode, 'dark');

    final rows = await database.customSelect('SELECT * FROM settings').get();
    expect(rows.map((row) => row.data), [
      {
        'key': 'mode',
        'value': 'dark',
        'updated_at': '2026-12-24T17:40:00.000Z',
      },
    ]);
  });

  test('a full disk refuses the value and keeps the one before', () async {
    await settings.write(SettingKey.mode, 'light');
    await fillDisk(database);

    await expectLater(
      settings.write(SettingKey.mode, 'a' * 100000),
      throwsA(isWriteFailure(isDiskFull: true)),
    );
    expect(await settings.read(SettingKey.mode), 'light');
  });
}
