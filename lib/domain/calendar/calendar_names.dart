// In the order of DateTime.weekday, Monday first.
const List<({String short, String long})> _weekdays = [
  (short: 'seg', long: 'segunda-feira'),
  (short: 'ter', long: 'terça-feira'),
  (short: 'qua', long: 'quarta-feira'),
  (short: 'qui', long: 'quinta-feira'),
  (short: 'sex', long: 'sexta-feira'),
  (short: 'sáb', long: 'sábado'),
  (short: 'dom', long: 'domingo'),
];

const List<({String short, String long})> _months = [
  (short: 'jan', long: 'janeiro'),
  (short: 'fev', long: 'fevereiro'),
  (short: 'mar', long: 'março'),
  (short: 'abr', long: 'abril'),
  (short: 'mai', long: 'maio'),
  (short: 'jun', long: 'junho'),
  (short: 'jul', long: 'julho'),
  (short: 'ago', long: 'agosto'),
  (short: 'set', long: 'setembro'),
  (short: 'out', long: 'outubro'),
  (short: 'nov', long: 'novembro'),
  (short: 'dez', long: 'dezembro'),
];

/// The short name of [weekday], from 1, Monday, to 7, as `seg`.
String weekdayShort(int weekday) => _weekdays[weekday - DateTime.monday].short;

/// The full name of [weekday], from 1, Monday, to 7, as `segunda-feira`.
String weekdayLong(int weekday) => _weekdays[weekday - DateTime.monday].long;

/// The short name of [month], from 1 to 12, as `dez`.
String monthShort(int month) => _months[month - DateTime.january].short;

/// The full name of [month], from 1 to 12, as `dezembro`.
String monthLong(int month) => _months[month - DateTime.january].long;
