import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/data/clock/read_now_provider.dart';
import 'package:terminasks/data/database/app_database_provider.dart';
import 'package:terminasks/data/routines/routines_repository.dart';

/// The routines saved in the database of the app.
final Provider<RoutinesRepository> routinesRepositoryProvider = Provider(
  (ref) => RoutinesRepository(
    ref.watch(appDatabaseProvider),
    now: ref.watch(readNowProvider),
  ),
);
