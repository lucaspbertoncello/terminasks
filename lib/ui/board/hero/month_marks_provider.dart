import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/data/tasks/tasks_repository_provider.dart';
import 'package:terminasks/domain/board/day_marks.dart';
import 'package:terminasks/domain/calendar/day.dart';

/// The marks of the days of a month, by its first day, now and after each
/// change.
///
/// A month that nobody watches any more is let go.
final monthMarksProvider = StreamProvider.autoDispose
    .family<Map<Day, DayMark>, Day>((ref, month) {
      return ref
          .watch(tasksRepositoryProvider)
          .watchBetween(month, month.monthEnd)
          .map(dayMarks);
    });
