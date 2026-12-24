import 'package:terminasks/domain/calendar/calendar_names.dart';
import 'package:terminasks/domain/calendar/clock_time.dart';

/// What the clock of the status bar shows of [moment], as `qui 24 dez 14:36`.
String clockLabel(DateTime moment) {
  final weekday = weekdayShort(moment.weekday);
  final month = monthShort(moment.month);
  final time = ClockTime(moment.hour, moment.minute).code;
  return '$weekday ${moment.day} $month $time';
}
