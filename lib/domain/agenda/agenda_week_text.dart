import 'package:terminasks/domain/calendar/calendar_names.dart';
import 'package:terminasks/domain/calendar/day.dart';

/// The week of [openDay], from its Monday to its Sunday, as `30 nov a 6 dez`.
String agendaWeekText(Day openDay) {
  final monday = openDay.weekStart;
  final sunday = monday.addDays(DateTime.daysPerWeek - 1);
  return '${_short(monday)} a ${_short(sunday)}';
}

String _short(Day day) => '${day.dayOfMonth} ${monthShort(day.month)}';
