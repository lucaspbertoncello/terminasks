import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/domain/board/board_columns.dart';
import 'package:terminasks/domain/board/board_filter.dart';
import 'package:terminasks/domain/categories/category.dart';
import 'package:terminasks/domain/categories/category_ids.dart';
import 'package:terminasks/domain/tasks/task.dart';
import 'package:terminasks/ui/board/categories/categories_provider.dart';
import 'package:terminasks/ui/board/filters/board_filter_provider.dart';
import 'package:terminasks/ui/board/motion/task_trips_provider.dart';
import 'package:terminasks/ui/board/routines/routine_parts_arrival_provider.dart';
import 'package:terminasks/ui/board/tasks/day_tasks_provider.dart';
import 'package:terminasks/ui/shared/reading/when_all_arrive.dart';

/// The open day on the board: its columns, how many tasks they show, how many
/// the day has, and whether the filter may leave some out.
typedef BoardView = ({
  List<BoardColumn> columns,
  int shownCount,
  int dayCount,
  bool isFiltered,
});

/// The board of the open day.
///
/// It is loading until the categories come too: without them, every task would
/// pass for one with no category. It waits for the parts of the routines too,
/// which the form needs, and for nothing else of them. A task on a trip passes
/// the filter until it gets there.
final Provider<AsyncValue<BoardView>> boardProvider = Provider((ref) {
  final tasks = ref.watch(dayTasksProvider);
  final categories = ref.watch(categoriesProvider);
  final parts = ref.watch(routinePartsArrivalProvider);
  final filter = ref.watch(boardFilterProvider);
  final trips = ref.watch(taskTripsProvider);
  return whenAllArrive(
    [tasks, categories, parts],
    () => _viewOf(
      tasks.requireValue,
      categories.requireValue,
      filter,
      trips.keys.toSet(),
    ),
  );
});

BoardView _viewOf(
  List<Task> dayTasks,
  List<Category> categories,
  BoardFilter filter,
  Set<String> travelers,
) {
  final columns = boardColumns(
    dayTasks,
    filter,
    categoryIds: categoryIds(categories),
    alwaysKept: travelers,
  );
  return (
    columns: columns,
    shownCount: columns.fold(0, (count, column) => count + column.tasks.length),
    dayCount: dayTasks.length,
    isFiltered: filter.isActive,
  );
}
