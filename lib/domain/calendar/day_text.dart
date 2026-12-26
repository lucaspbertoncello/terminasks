import 'package:terminasks/domain/calendar/calendar_names.dart';
import 'package:terminasks/domain/calendar/day.dart';

/// [day] without its year, as `25 de dezembro`.
String dayAndMonth(Day day) => '${day.dayOfMonth} de ${monthLong(day.month)}';

/// [day] as its short weekday and its number, as `sáb 26`.
String shortDay(Day day) => '${weekdayShort(day.weekday)} ${day.dayOfMonth}';

/// [day] in digits and without its year, as `25/12`.
String dayMonthDigits(Day day) {
  final dayOfMonth = '${day.dayOfMonth}'.padLeft(2, '0');
  return '$dayOfMonth/${'${day.month}'.padLeft(2, '0')}';
}

/// How a notice tells [day], as `sex, 25 de dezembro`.
String noticeDate(Day day) {
  return '${weekdayShort(day.weekday)}, ${dayAndMonth(day)}';
}

/// What the screen reader says of [day] without its year, as
/// `quinta-feira, 24 de dezembro`.
String weekdayAndDay(Day day) {
  return '${weekdayLong(day.weekday)}, ${dayAndMonth(day)}';
}

/// What the screen reader says of the date of the open [day].
String openDateLabel(Day day, {required bool isToday}) {
  final date = '${weekdayAndDay(day)} de ${day.year}';
  return isToday ? '$date, hoje' : date;
}
