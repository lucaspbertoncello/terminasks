import 'package:terminasks/domain/agenda/day_span.dart';
import 'package:terminasks/domain/calendar/clock_time.dart';

/// The hours of [span], as `14:00–15:00`.
String spanHours(DaySpan span) {
  final start = ClockTime.ofMinute(span.start).code;
  final end = ClockTime.ofMinute(span.end).code;
  return '$start–$end';
}
