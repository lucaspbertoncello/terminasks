import 'package:terminasks/domain/calendar/calendar_names.dart';
import 'package:terminasks/domain/calendar/day.dart';

/// [day] without its year, as `25 de dezembro`.
String dayAndMonth(Day day) => '${day.dayOfMonth} de ${monthLong(day.month)}';

/// [day] in digits and without its year, as `25/12`.
String dayMonthDigits(Day day) {
  final dayOfMonth = '${day.dayOfMonth}'.padLeft(2, '0');
  return '$dayOfMonth/${'${day.month}'.padLeft(2, '0')}';
}

/// How a notice tells [day], as `sex, 25 de dezembro`.
String noticeDate(Day day) {
  return '${weekdayShort(day.weekday)}, ${dayAndMonth(day)}';
}
