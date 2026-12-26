import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/data/tasks/tasks_repository_provider.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/tasks/task.dart';
import 'package:terminasks/ui/board/tasks/is_same_task_list.dart';

/// The tasks of a week, by its Monday, now and after each change.
///
/// A week that nobody watches any more is let go.
final weekTasksProvider = StreamNotifierProvider.autoDispose
    .family<WeekTasksNotifier, List<Task>, Day>(WeekTasksNotifier.new);

/// Follows the tasks of one week in the database.
class WeekTasksNotifier extends StreamNotifier<List<Task>> {
  /// Creates the one of the week that starts on [_monday].
  WeekTasksNotifier(this._monday);

  final Day _monday;

  @override
  Stream<List<Task>> build() {
    final sunday = _monday.addDays(DateTime.daysPerWeek - 1);
    return ref.watch(tasksRepositoryProvider).watchBetween(_monday, sunday);
  }

  @override
  bool updateShouldNotify(
    AsyncValue<List<Task>> previous,
    AsyncValue<List<Task>> next,
  ) {
    return !isSameTaskList(previous, next) &&
        super.updateShouldNotify(previous, next);
  }
}
