import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:terminasks/data/clock/read_now_provider.dart';
import 'package:terminasks/data/database/app_database_provider.dart';
import 'package:terminasks/data/tasks/tasks_repository.dart';
import 'package:terminasks/data/tasks/tasks_repository_provider.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/tasks/task.dart';

/// How long each reading takes to arrive.
final class ReadingDelay {
  /// Nothing, until a test says otherwise.
  Duration time = Duration.zero;
}

final class _SlowTasksRepository extends TasksRepository {
  _SlowTasksRepository(super._database, this._delay, {required super.now});

  final ReadingDelay _delay;

  @override
  Stream<List<Task>> watchBetween(Day first, Day last) {
    return super.watchBetween(first, last).asyncMap((tasks) async {
      if (_delay.time > Duration.zero) {
        await Future<void>.delayed(_delay.time);
      }
      return tasks;
    });
  }
}

/// Makes each list of tasks reach the screen only after [delay].
Override slowTasksRepository(ReadingDelay delay) {
  return tasksRepositoryProvider.overrideWith(
    (ref) => _SlowTasksRepository(
      ref.watch(appDatabaseProvider),
      delay,
      now: ref.watch(readNowProvider),
    ),
  );
}
