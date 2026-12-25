import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/domain/board/day_marks.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/ui/board/day/open_day_provider.dart';
import 'package:terminasks/ui/board/tasks/week_tasks_provider.dart';

/// The marks of the days of the week on screen: none while it loads, and none
/// when the reading fails.
final Provider<Map<Day, DayMark>> dayMarksProvider = Provider((ref) {
  final monday = ref.watch(openDayProvider.select((day) => day.weekStart));
  return ref
      .watch(weekTasksProvider(monday))
      .maybeWhen(data: dayMarks, orElse: () => const {});
});
