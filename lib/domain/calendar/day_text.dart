import 'package:terminasks/domain/calendar/calendar_names.dart';
import 'package:terminasks/domain/calendar/day.dart';

/// [day] without its year, as `25 de dezembro`.
String dayAndMonth(Day day) => '${day.dayOfMonth} de ${monthLong(day.month)}';

/// How a notice tells [day], as `sex, 25 de dezembro`.
String noticeDate(Day day) {
  return '${weekdayShort(day.weekday)}, ${dayAndMonth(day)}';
}
