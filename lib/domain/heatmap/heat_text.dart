import 'package:terminasks/domain/calendar/calendar_names.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/calendar/day_text.dart';
import 'package:terminasks/domain/calendar/length_text.dart';
import 'package:terminasks/domain/calendar/month_days.dart';
import 'package:terminasks/domain/heatmap/heat_day.dart';
import 'package:terminasks/domain/heatmap/heat_unit.dart';

/// What a cell tells, as `qui 02 jan · 2 feitas de 3 · 3h30`.
String heatDayText(Day day, HeatDay heatDay) {
  final total = heatDay.total > 0 ? ' de ${heatDay.total}' : '';
  return [
    '${weekdayShort(day.weekday)} ${_shortDate(day)}',
    '${heatDoneText(heatDay.done)}$total',
    if (heatDay.minutes > 0) lengthText(heatDay.minutes),
  ].join(' · ');
}

/// How long [minutes] are, as `45min`, `3h` or `2h30`, and `0h` for none.
String heatTimeText(int minutes) => minutes == 0 ? '0h' : lengthText(minutes);

/// The name of the stretch that [unit] covers around [day], as
/// `semana de 21 dez a 27 dez`.
String stretchTitle(HeatUnit unit, Day day) {
  final stretch = unit.stretchOf(day);
  return switch (unit) {
    HeatUnit.day => '${weekdayLong(day.weekday)}, ${dayAndMonth(day)}',
    HeatUnit.week =>
      'semana de ${_shortDate(stretch.first)} a ${_shortDate(stretch.last)}',
    HeatUnit.month => monthTitle(day),
    HeatUnit.year => 'o ano de ${day.year}',
  };
}

/// How many are done, as `2 feitas`, `1 feita` or `nada feito`.
String heatDoneText(int done) => switch (done) {
  0 => 'nada feito',
  1 => '1 feita',
  _ => '$done feitas',
};

// The number with two digits and the short month, as `02 jan`.
String _shortDate(Day day) {
  return '${'${day.dayOfMonth}'.padLeft(2, '0')} ${monthShort(day.month)}';
}
