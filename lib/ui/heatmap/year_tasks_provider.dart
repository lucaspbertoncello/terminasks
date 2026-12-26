import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/data/tasks/tasks_repository_provider.dart';
import 'package:terminasks/domain/heatmap/heat_year.dart';
import 'package:terminasks/domain/tasks/task.dart';
import 'package:terminasks/ui/board/day/today_provider.dart';
import 'package:terminasks/ui/board/tasks/is_same_task_list.dart';

/// The tasks of a year up to today, now and after each change.
///
/// A year that nobody watches any more is let go.
final yearTasksProvider = StreamNotifierProvider.autoDispose
    .family<YearTasksNotifier, List<Task>, int>(YearTasksNotifier.new);

/// Follows the tasks of one year in the database.
class YearTasksNotifier extends StreamNotifier<List<Task>> {
  /// Creates the one of [_year].
  YearTasksNotifier(this._year);

  final int _year;

  @override
  Stream<List<Task>> build() {
    final HeatYear(:first, last: end) = HeatYear(_year);
    // Only the last day that counts: a year that is over is not read again when
    // the day turns.
    final last = ref.watch(
      todayProvider.select((today) => today.isBefore(end) ? today : end),
    );
    if (last.isBefore(first)) {
      return Stream.value(const []);
    }
    return ref.watch(tasksRepositoryProvider).watchBetween(first, last);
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
