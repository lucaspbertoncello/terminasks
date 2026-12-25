import 'package:terminasks/data/database/app_database.dart';
import 'package:terminasks/data/database/guard_write.dart';
import 'package:terminasks/domain/settings/setting_key.dart';

/// Reads and saves the preferences.
class SettingsRepository {
  /// Creates the repository over a database, with `now` as its clock.
  const SettingsRepository(this._database, {required this._now});

  final AppDatabase _database;
  final DateTime Function() _now;

  /// The saved value of [key], or null when it was never saved.
  Future<String?> read(SettingKey key) async {
    final query = _database.select(_database.settingsTable)
      ..where((row) => row.key.equals(key.code));
    final row = await query.getSingleOrNull();
    return row?.value;
  }

  /// Saves [value] under [key], in place of the one before.
  ///
  /// Throws a `WriteFailure` when the database refuses it.
  Future<void> write(SettingKey key, String value) {
    final row = SettingRow(key: key.code, value: value, updatedAt: _now());
    return guardWrite(
      () => _database.into(_database.settingsTable).insertOnConflictUpdate(row),
    );
  }
}
