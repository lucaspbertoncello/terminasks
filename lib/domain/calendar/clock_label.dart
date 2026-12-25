import 'package:terminasks/domain/calendar/clock_time.dart';

// In the order of DateTime.weekday, Monday first.
const List<String> _weekdays = [
  'seg',
  'ter',
  'qua',
  'qui',
  'sex',
  'sáb',
  'dom',
];

const List<String> _months = [
  'jan',
  'fev',
  'mar',
  'abr',
  'mai',
  'jun',
  'jul',
  'ago',
  'set',
  'out',
  'nov',
  'dez',
];

/// What the clock of the status bar shows of [moment], as `qui 24 dez 14:36`.
String clockLabel(DateTime moment) {
  final weekday = _weekdays[moment.weekday - DateTime.monday];
  final month = _months[moment.month - DateTime.january];
  final time = ClockTime(moment.hour, moment.minute).code;
  return '$weekday ${moment.day} $month $time';
}
