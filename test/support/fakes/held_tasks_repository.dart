import 'dart:async';

import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:terminasks/data/clock/read_now_provider.dart';
import 'package:terminasks/data/database/app_database_provider.dart';
import 'package:terminasks/data/tasks/tasks_repository.dart';
import 'package:terminasks/data/tasks/tasks_repository_provider.dart';
import 'package:terminasks/domain/notes/new_note.dart';
import 'package:terminasks/domain/tasks/task.dart';

/// The tasks in the database of the app, which saves none before [answer], nor
/// after [hold].
final class HeldTasksRepository extends TasksRepository {
  /// Creates the repository.
  HeldTasksRepository(super._database, {required super.now});

  Completer<void> _answered = Completer<void>();

  /// Lets go of what is waiting to be saved, and of what comes after.
  void answer() => _answered.complete();

  /// Keeps what is saved from now on waiting for another [answer].
  void hold() => _answered = Completer<void>();

  @override
  Future<void> save(Task task, {NewNote? note}) async {
    await _answered.future;
    await super.save(task, note: note);
  }
}

/// Puts a [HeldTasksRepository] in the place of the one of the app.
final Override heldTasksRepository = tasksRepositoryProvider.overrideWith(
  (ref) => HeldTasksRepository(
    ref.watch(appDatabaseProvider),
    now: ref.watch(readNowProvider),
  ),
);
