import 'dart:math';

import 'package:terminasks/domain/calendar/clock_time.dart';
import 'package:terminasks/domain/routines/weekdays.dart';
import 'package:terminasks/domain/tasks/form/block_length.dart';
import 'package:terminasks/domain/tasks/task_draft.dart';
import 'package:terminasks/domain/tasks/task_priority.dart';

/// How long the block is of a routine that ends at 00:00, where nothing comes
/// before the end.
const int _midnightBlockMinutes = 15;

/// What a part of a routine asks for.
final class RoutineContent {
  /// Creates the content with the values as they are, checking none of them:
  /// the rules that give them are in [RoutineContent.of].
  const RoutineContent({
    required this.title,
    required this.description,
    required this.categoryId,
    required this.noteId,
    required this.priority,
    required this.startTime,
    required this.endTime,
    required this.hasNoTime,
    required this.weekdays,
  });

  /// What the form asks for in [draft], on [weekdays].
  ///
  /// A routine always has a start: with none, it is one hour before the end,
  /// and never before 00:00. An end at 00:00 then becomes 00:15.
  ///
  /// Throws an [ArgumentError] when [weekdays] is empty.
  factory RoutineContent.of(TaskDraft draft, Weekdays weekdays) {
    if (weekdays.isEmpty) {
      throw ArgumentError.value(weekdays, 'weekdays', 'has no day');
    }
    final times = draft.times;
    final start = times.start ?? _blockBefore(times.end);
    final end = start == times.end
        ? carriedEnd(start, minutes: _midnightBlockMinutes)
        : times.end;
    return RoutineContent(
      title: draft.title,
      description: draft.description,
      categoryId: draft.categoryId,
      noteId: draft.note?.id,
      priority: draft.priority,
      startTime: start,
      endTime: end,
      hasNoTime: times.hasNoTime,
      weekdays: weekdays,
    );
  }

  static ClockTime _blockBefore(ClockTime end) {
    return ClockTime.ofMinute(max(end.minuteOfDay - usualBlockMinutes, 0));
  }

  /// What is to be done.
  final String title;

  /// More about it, or empty.
  final String description;

  /// The category, or null.
  final String? categoryId;

  /// The note it points at, or null.
  final String? noteId;

  /// How much it matters.
  final TaskPriority priority;

  /// When it starts.
  final ClockTime startTime;

  /// The time of the deadline.
  final ClockTime endTime;

  /// Whether it may be done at any time of the day.
  final bool hasNoTime;

  /// The days of the week it falls on.
  final Weekdays weekdays;

  @override
  bool operator ==(Object other) =>
      other is RoutineContent &&
      other.title == title &&
      other.description == description &&
      other.categoryId == categoryId &&
      other.noteId == noteId &&
      other.priority == priority &&
      other.startTime == startTime &&
      other.endTime == endTime &&
      other.hasNoTime == hasNoTime &&
      other.weekdays == weekdays;

  @override
  int get hashCode => Object.hash(
    title,
    description,
    categoryId,
    noteId,
    priority,
    startTime,
    endTime,
    hasNoTime,
    weekdays,
  );

  @override
  String toString() =>
      'RoutineContent(title: $title, description: $description, '
      'categoryId: $categoryId, noteId: $noteId, priority: ${priority.name}, '
      'startTime: $startTime, endTime: $endTime, hasNoTime: $hasNoTime, '
      'weekdays: ${weekdays.inOrder})';
}
