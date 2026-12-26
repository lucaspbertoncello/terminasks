import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/domain/heatmap/heatmap.dart';
import 'package:terminasks/ui/board/categories/categories_provider.dart';
import 'package:terminasks/ui/board/day/open_day_provider.dart';
import 'package:terminasks/ui/board/day/today_provider.dart';
import 'package:terminasks/ui/board/routines/routine_parts_arrival_provider.dart';
import 'package:terminasks/ui/heatmap/heat_choice_provider.dart';
import 'package:terminasks/ui/heatmap/year_tasks_provider.dart';

/// The heatmap of the year of the open day.
///
/// It is loading until the tasks, the categories and the parts of the routines
/// come, as the board and the agenda. A failure is worth more than what was
/// read before it. The tasks are only read again for another year.
final Provider<AsyncValue<Heatmap>> heatmapProvider = Provider.autoDispose((
  ref,
) {
  final openDay = ref.watch(openDayProvider);
  final today = ref.watch(todayProvider);
  final choice = ref.watch(heatChoiceProvider);
  final tasks = ref.watch(yearTasksProvider(openDay.year));
  final categories = ref.watch(categoriesProvider);
  final parts = ref.watch(routinePartsArrivalProvider);
  return switch ((tasks, categories, parts)) {
    (AsyncError(:final error, :final stackTrace), _, _) ||
    (_, AsyncError(:final error, :final stackTrace), _) ||
    (
      _,
      _,
      AsyncError(:final error, :final stackTrace),
    ) => AsyncError(error, stackTrace),
    (
      AsyncData(value: final tasks),
      AsyncData(value: final categories),
      AsyncData(),
    ) =>
      AsyncData(
        Heatmap.of(
          tasks,
          categories: categories,
          choice: choice,
          openDay: openDay,
          today: today,
        ),
      ),
    _ => const AsyncLoading(),
  };
});
