import 'package:terminasks/domain/agenda/day_span.dart';
import 'package:terminasks/domain/calendar/clock_time.dart';
import 'package:terminasks/domain/calendar/hours_text.dart';

/// The hours of [span], as `14:00–15:00`.
String spanHours(DaySpan span) {
  return hoursText(
    ClockTime.ofMinute(span.start),
    ClockTime.ofMinute(span.end),
  );
}
