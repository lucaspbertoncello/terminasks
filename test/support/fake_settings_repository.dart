import 'dart:async';

import 'package:terminasks/data/settings/settings_repository.dart';
import 'package:terminasks/domain/settings/setting_key.dart';

/// A repository with no database: it writes down in [written] what it saved.
final class FakeSettingsRepository implements SettingsRepository {
  /// Creates a repository whose writes throw [failure], when there is one, and
  /// wait for [gate], when there is one.
  FakeSettingsRepository({this.failure, this.gate});

  /// What every write throws.
  final Object? failure;

  /// What every write waits for.
  final Completer<void>? gate;

  /// What was saved, in order.
  final List<(SettingKey, String)> written = [];

  @override
  Future<String?> read(SettingKey key) async => null;

  @override
  Future<void> write(SettingKey key, String value) async {
    await gate?.future;
    if (failure case final failure?) {
      throw failure;
    }
    written.add((key, value));
  }
}
