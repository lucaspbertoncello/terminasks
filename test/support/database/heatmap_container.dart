import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:terminasks/data/database/app_database.dart';
import 'package:terminasks/data/database/app_database_provider.dart';
import 'package:terminasks/data/tasks/tasks_repository_provider.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/categories/category.dart';
import 'package:terminasks/domain/heatmap/heat_choice.dart';
import 'package:terminasks/domain/heatmap/heatmap.dart';
import 'package:terminasks/domain/routines/routine_part.dart';
import 'package:terminasks/domain/tasks/task.dart';
import 'package:terminasks/ui/heatmap/heatmap_provider.dart';
import 'package:terminasks/ui/heatmap/initial_heat_choice_provider.dart';

import '../fakes/watched_tasks_repository.dart';
import 'board_container.dart';

/// The providers of [boardContainer] for an app whose heatmap opens with
/// [choice], writing down who follows the tasks. With [tasksRead], it is what
/// they read in place of the database.
Future<ProviderContainer> heatmapContainer({
  List<Task> tasks = const [],
  List<RoutinePart> parts = const [],
  List<Category>? categories,
  HeatChoice choice = const HeatChoice(),
  Stream<List<Task>> Function()? tasksRead,
  List<Override> overrides = const [],
}) {
  return boardContainer(
    tasks: tasks,
    parts: parts,
    categories: categories,
    overrides: [
      watchedTasksRepository(answer: tasksRead),
      initialHeatChoiceProvider.overrideWithValue(choice),
      ...overrides,
    ],
  );
}

/// What the tests of the heatmap ask of its providers.
extension HeatmapProviders on ProviderContainer {
  /// The database under the providers.
  AppDatabase get database => read(appDatabaseProvider);

  WatchedTasksRepository get _tasks =>
      read(tasksRepositoryProvider) as WatchedTasksRepository;

  /// Watches the map as the screen does, and gives what it says when asked.
  AsyncValue<Heatmap> Function() watchHeatmap() {
    return listen(heatmapProvider, (_, _) {}).read;
  }

  /// How many times the tasks of [year] were asked for. The week of the open
  /// day does not count.
  int readsOf(int year) {
    return _tasks.asked.where((first) => first == Day(year, 1, 1)).length;
  }

  /// How many of the readings of [year] were let go.
  int letGoOf(int year) {
    return _tasks.letGo.where((first) => first == Day(year, 1, 1)).length;
  }
}
