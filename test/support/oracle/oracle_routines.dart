import 'package:terminasks/domain/calendar/clock_time.dart';
import 'package:terminasks/domain/routines/routine_content.dart';
import 'package:terminasks/domain/routines/routine_part.dart';
import 'package:terminasks/domain/routines/weekdays.dart';

import 'oracle_file.dart';
import 'oracle_tasks.dart';

/// The part of a routine written in [json], an object of an oracle file.
RoutinePart oraclePart(Object? json) {
  final fields = json as Map<String, Object?>;
  final untilDay = fields['untilDay'];
  return RoutinePart(
    id: fields['id'] as String,
    routineId: fields['routineId'] as String,
    sinceDay: oracleDay(fields['sinceDay']),
    untilDay: untilDay == null ? null : oracleDay(untilDay),
    content: RoutineContent(
      title: fields['title'] as String,
      description: fields['description'] as String,
      categoryId: fields['categoryId'] as String?,
      priority: oraclePriority(fields['priority']),
      startTime: _time(fields, 'startTime'),
      endTime: _time(fields, 'endTime'),
      hasNoTime: fields['hasNoTime'] as bool,
      weekdays: Weekdays((fields['weekdays'] as List<Object?>).cast<int>()),
    ),
  );
}

ClockTime _time(Map<String, Object?> fields, String name) {
  final time = oracleTime(fields[name]);
  if (time == null) {
    throw FormatException('This part has no $name', fields['id']);
  }
  return time;
}
