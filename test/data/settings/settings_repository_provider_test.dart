import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/clock/read_now_provider.dart';
import 'package:terminasks/data/database/app_database.dart';
import 'package:terminasks/data/database/app_database_provider.dart';
import 'package:terminasks/data/settings/settings_repository_provider.dart';
import 'package:terminasks/domain/settings/setting_key.dart';

void main() {
  test('saves in the database of the app, at the time of the app', () async {
    final database = AppDatabase(NativeDatabase.memory());
    addTearDown(database.close);
    final container = ProviderContainer.test(
      overrides: [
        appDatabaseProvider.overrideWithValue(database),
        readNowProvider.overrideWithValue(
          () => DateTime.utc(2026, 12, 24, 17, 36),
        ),
      ],
    );

    await container
        .read(settingsRepositoryProvider)
        .write(SettingKey.mode, 'light');

    final rows = await database.customSelect('SELECT * FROM settings').get();
    expect(rows.single.data, {
      'key': 'mode',
      'value': 'light',
      'updated_at': '2026-12-24T17:36:00.000Z',
    });
  });
}
