import 'dart:async';

import 'package:terminasks/data/settings/settings_repository.dart';
import 'package:terminasks/domain/settings/setting_key.dart';

/// A repository with no database: it writes down in [written] what it saved.
final class FakeSettingsRepository implements SettingsRepository {
  /// Creates a repository whose writes throw [failure], when there is one, and
  /// wait for [gate], when there is one.
  FakeSettingsRepository({this.failure, this.failingWrite, this.gate});

  /// What the writes throw. A test may change it with the app on the screen.
  Object? failure;

  /// The only write that throws [failure], counting from 1; null for all of
  /// them.
  final int? failingWrite;

  /// What every write waits for.
  final Completer<void>? gate;

  /// What was saved, in order.
  final List<(SettingKey, String)> written = [];

  int _writes = 0;

  @override
  Future<String?> read(SettingKey key) async => null;

  @override
  Future<void> write(SettingKey key, String value) async {
    final write = ++_writes;
    await gate?.future;
    final fails = failingWrite == null || failingWrite == write;
    if (failure case final failure? when fails) {
      throw failure;
    }
    written.add((key, value));
  }
}
