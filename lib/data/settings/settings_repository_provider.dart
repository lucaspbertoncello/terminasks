import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/data/clock/read_now_provider.dart';
import 'package:terminasks/data/database/app_database_provider.dart';
import 'package:terminasks/data/settings/settings_repository.dart';

/// The preferences saved in the database of the app.
final Provider<SettingsRepository> settingsRepositoryProvider = Provider(
  (ref) => SettingsRepository(
    ref.watch(appDatabaseProvider),
    now: ref.watch(readNowProvider),
  ),
);
