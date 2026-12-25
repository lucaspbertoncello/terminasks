import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/data/database/app_database_provider.dart';
import 'package:terminasks/data/tasks/tasks_repository_provider.dart';
import 'package:terminasks/domain/board/board_filter.dart';
import 'package:terminasks/domain/categories/category.dart';
import 'package:terminasks/domain/routines/routine_part.dart';
import 'package:terminasks/domain/tasks/task.dart';
import 'package:terminasks/ui/board/actions/task_actions.dart';
import 'package:terminasks/ui/board/actions/task_actions_provider.dart';
import 'package:terminasks/ui/notice/announce_provider.dart';

import '../fakes/watched_tasks_repository.dart';
import 'board_container.dart';

/// The board with some tasks, writing down what is saved and announced.
final class ActionsScene {
  ActionsScene._(this.container, this.announced);

  /// Creates the scene, with the board not loaded yet. The [categories] take
  /// the place of the five of a new database, and the routines are the ones
  /// that have [parts].
  static Future<ActionsScene> of(
    List<Task> tasks, {
    List<RoutinePart> parts = const [],
    List<Category>? categories,
    BoardFilter filter = BoardFilter.empty,
  }) async {
    final announced = <String>[];
    final container = await boardContainer(
      tasks: tasks,
      parts: parts,
      categories: categories,
      filter: filter,
      overrides: [
        watchedTasksRepository(),
        announceProvider.overrideWithValue(announced.add),
      ],
    );
    return ActionsScene._(container, announced);
  }

  /// The providers of the board.
  final ProviderContainer container;

  /// What the screen reader was told, in order.
  final List<String> announced;

  /// What the person may do.
  TaskActions get actions => container.read(taskActionsProvider);

  /// Each task given to `save`, in order, refused or not.
  List<Task> get saved =>
      (container.read(tasksRepositoryProvider) as WatchedTasksRepository).saved;

  /// The task with this [id] in the database, or null when there is none.
  Future<Task?> find(String id) {
    return container.read(tasksRepositoryProvider).find(id);
  }

  /// Makes the database refuse any change of the task with this [id].
  Future<void> refuseChangesOf(String id) {
    return container
        .read(appDatabaseProvider)
        .customStatement(
          'CREATE TRIGGER refusal BEFORE UPDATE ON tasks '
          "WHEN OLD.id = '$id' BEGIN SELECT RAISE(ABORT, 'refused'); END",
        );
  }

  /// Takes the tasks out of reach: every reading fails from now on.
  Future<void> breakReading() {
    return container
        .read(appDatabaseProvider)
        .customStatement('ALTER TABLE tasks RENAME TO lost_tasks');
  }
}
