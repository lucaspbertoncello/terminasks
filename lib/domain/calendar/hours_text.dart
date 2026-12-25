import 'package:terminasks/domain/calendar/clock_time.dart';

/// The hours that end at [end], as `15:00–16:00`, or only [end] when there is
/// no [start].
String hoursText(ClockTime? start, ClockTime end) {
  return start == null ? '$end' : '$start–$end';
}
