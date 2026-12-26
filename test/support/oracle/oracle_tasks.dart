import 'package:terminasks/domain/calendar/clock_time.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/tasks/task.dart';
import 'package:terminasks/domain/tasks/task_priority.dart';
import 'package:terminasks/domain/tasks/task_status.dart';

import 'oracle_file.dart';

/// The task written in [json], an object of an oracle file.
Task oracleTask(Object? json) {
  final fields = json as Map<String, Object?>;
  final endTime = oracleTime(fields['endTime']);
  if (endTime == null) {
    throw FormatException('This task has no end', fields['id']);
  }
  return Task(
    id: fields['id'] as String,
    title: fields['title'] as String,
    description: fields['description'] as String,
    day: oracleDay(fields['day']),
    dueDay: oracleDay(fields['dueDay']),
    startTime: oracleTime(fields['startTime']),
    endTime: endTime,
    hasNoTime: fields['hasNoTime'] as bool,
    status: oracleStatus(fields['status']),
    priority: oraclePriority(fields['priority']),
    position: (fields['position'] as num).toDouble(),
    categoryId: fields['categoryId'] as String?,
    noteId: null,
    lateFromDay: oracleDayOrNull(fields['lateFromDay']),
    doneOnDay: oracleDayOrNull(fields['doneOnDay']),
    routineId: fields['routineId'] as String?,
  );
}

/// The status written as [code] in an oracle file.
TaskStatus oracleStatus(Object? code) {
  return TaskStatus.values.singleWhere((status) => status.code == code);
}

/// The priority written as [level] in an oracle file.
TaskPriority oraclePriority(Object? level) {
  return TaskPriority.values.singleWhere((priority) => priority.level == level);
}

/// The time written as [code] in an oracle file, or null when it is null or
/// blank, as a field of the form that was left empty.
///
/// Throws a [FormatException] when the text is not a time.
ClockTime? oracleTime(Object? code) {
  if (code == null || code == '') {
    return null;
  }
  final time = ClockTime.tryParse(code as String);
  if (time == null) {
    throw FormatException('This is not a time', code);
  }
  return time;
}

/// The day written as [code] in an oracle file, or null when it is null.
Day? oracleDayOrNull(Object? code) => code == null ? null : oracleDay(code);
