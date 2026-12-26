import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:terminasks/data/clock/read_now_provider.dart';
import 'package:terminasks/data/database/app_database_provider.dart';
import 'package:terminasks/data/tasks/tasks_repository.dart';
import 'package:terminasks/data/tasks/tasks_repository_provider.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/notes/new_note.dart';
import 'package:terminasks/domain/tasks/task.dart';

/// The tasks in the database of the app, writing down who follows them and what
/// is saved.
final class WatchedTasksRepository extends TasksRepository {
  /// Creates the repository. With [_answer], it is what `watchBetween` gives,
  /// in place of what is in the database.
  WatchedTasksRepository(super._database, {required super.now, this._answer});

  final Stream<List<Task>> Function()? _answer;

  /// The first day of each `watchBetween` asked, in order.
  final List<Day> asked = [];

  /// The first day of each `watchBetween` that was let go, in order.
  final List<Day> letGo = [];

  /// Each task given to `save`, in order, refused or not.
  final List<Task> saved = [];

  @override
  Stream<List<Task>> watchBetween(Day first, Day last) {
    asked.add(first);
    final answer = _answer;
    return _follow(
      first,
      answer == null ? super.watchBetween(first, last) : answer(),
    );
  }

  @override
  Future<void> save(Task task, {NewNote? note}) {
    saved.add(task);
    return super.save(task, note: note);
  }

  Stream<List<Task>> _follow(Day first, Stream<List<Task>> tasks) async* {
    try {
      yield* tasks;
    } finally {
      letGo.add(first);
    }
  }
}

/// Puts a [WatchedTasksRepository] in the place of the one of the app.
Override watchedTasksRepository({Stream<List<Task>> Function()? answer}) {
  return tasksRepositoryProvider.overrideWith(
    (ref) => WatchedTasksRepository(
      ref.watch(appDatabaseProvider),
      now: ref.watch(readNowProvider),
      answer: answer,
    ),
  );
}
