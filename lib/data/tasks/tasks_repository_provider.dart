import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/data/clock/read_now_provider.dart';
import 'package:terminasks/data/database/app_database_provider.dart';
import 'package:terminasks/data/tasks/tasks_repository.dart';

/// The tasks saved in the database of the app.
final Provider<TasksRepository> tasksRepositoryProvider = Provider(
  (ref) => TasksRepository(
    ref.watch(appDatabaseProvider),
    now: ref.watch(readNowProvider),
  ),
);
