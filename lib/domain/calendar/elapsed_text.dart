import 'package:terminasks/domain/calendar/day.dart';

const int _monthsInYear = 12;
const int _yearsInCentury = 100;

/// How long ago [from] was on the day [to], as `4 dias`, `1 mês`, `3 anos` or
/// `2 séculos`; null when [from] is not in the past.
String? elapsedText(Day from, Day to) {
  final days = from.daysUntil(to);
  if (days <= 0) {
    return null;
  }
  final months = _fullMonths(from, to);
  if (months < 1) {
    return _counted(days, 'dia', 'dias');
  }
  if (months < _monthsInYear) {
    return _counted(months, 'mês', 'meses');
  }
  final years = months ~/ _monthsInYear;
  return years < _yearsInCentury
      ? _counted(years, 'ano', 'anos')
      : _counted(years ~/ _yearsInCentury, 'século', 'séculos');
}

// A month is full only when the day of the month is reached again.
int _fullMonths(Day from, Day to) {
  final months = (to.year - from.year) * _monthsInYear + to.month - from.month;
  return to.dayOfMonth < from.dayOfMonth ? months - 1 : months;
}

String _counted(int count, String one, String many) {
  return '$count ${count == 1 ? one : many}';
}
