import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:terminasks/data/database/app_database.dart';
import 'package:terminasks/data/database/app_database_provider.dart';
import 'package:terminasks/data/tasks/tasks_repository_provider.dart';
import 'package:terminasks/domain/board/board_filter.dart';
import 'package:terminasks/domain/categories/category.dart';
import 'package:terminasks/domain/notes/book/note_book.dart';
import 'package:terminasks/domain/routines/routine_part.dart';
import 'package:terminasks/domain/tasks/task.dart';
import 'package:terminasks/ui/board/actions/routine_actions.dart';
import 'package:terminasks/ui/board/actions/routine_actions_provider.dart';
import 'package:terminasks/ui/board/actions/task_actions.dart';
import 'package:terminasks/ui/board/actions/task_actions_provider.dart';
import 'package:terminasks/ui/notice/announce_provider.dart';
import 'package:terminasks/ui/notice/toast_provider.dart';
import 'package:terminasks/ui/status_bar/status_message.dart';
import 'package:terminasks/ui/status_bar/status_message_provider.dart';

import '../fakes/watched_tasks_repository.dart';
import 'board_container.dart';
import 'refused_writes.dart';

/// The board with some tasks, writing down what is saved and announced.
final class ActionsScene {
  ActionsScene._(this.container, this.announced);

  /// Creates the scene, with the board not loaded yet. The [categories] take
  /// the place of the five of a new database, the routines are the ones that
  /// have [parts], and the [removed], ids among [tasks], were deleted from
  /// their day. The notes of [book] are saved ahead of the tasks.
  static Future<ActionsScene> of(
    List<Task> tasks, {
    List<RoutinePart> parts = const [],
    Set<String> removed = const {},
    List<Category>? categories,
    NoteBook? book,
    BoardFilter filter = BoardFilter.empty,
    List<Override> overrides = const [],
  }) async {
    final announced = <String>[];
    final container = await boardContainer(
      tasks: tasks,
      parts: parts,
      removed: removed,
      categories: categories,
      book: book,
      filter: filter,
      overrides: [
        watchedTasksRepository(),
        announceProvider.overrideWithValue(announced.add),
        ...overrides,
      ],
    );
    return ActionsScene._(container, announced);
  }

  /// The providers of the board.
  final ProviderContainer container;

  /// What the screen reader was told, in order.
  final List<String> announced;

  /// What the person may do to a task.
  TaskActions get actions => container.read(taskActionsProvider);

  /// What the person may do to a routine.
  RoutineActions get routineActions => container.read(routineActionsProvider);

  /// The database under the providers.
  AppDatabase get database => container.read(appDatabaseProvider);

  /// What the status bar says, or null when it says nothing.
  StatusMessage? get message => container.read(statusMessageProvider);

  /// What each toast on screen says, the oldest first.
  List<String> get toasts => [
    for (final toast in container.read(toastProvider)) toast.text,
  ];

  /// Each task given to `save`, in order, refused or not.
  List<Task> get saved =>
      (container.read(tasksRepositoryProvider) as WatchedTasksRepository).saved;

  /// The task with this [id] in the database, or null when there is none.
  Future<Task?> find(String id) {
    return container.read(tasksRepositoryProvider).find(id);
  }

  /// Makes the database refuse any change of the task with this [id].
  Future<void> refuseChangesOf(String id) {
    return refuseChanges(database, id);
  }

  /// Takes the tasks out of reach: every reading fails from now on.
  Future<void> breakReading() {
    return database.customStatement('ALTER TABLE tasks RENAME TO lost_tasks');
  }
}
