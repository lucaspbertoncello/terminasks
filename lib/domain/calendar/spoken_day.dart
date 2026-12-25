import 'package:terminasks/domain/board/day_marks.dart';
import 'package:terminasks/domain/calendar/calendar_names.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/calendar/day_text.dart';
import 'package:terminasks/domain/tasks/day_progress.dart';

/// What the screen reader says of the tab of [day], with what [mark] counts
/// there.
String dayTabLabel(Day day, DayMark? mark) {
  final openCount = mark?.openCount ?? 0;
  final lateCount = mark?.lateCount ?? 0;
  return [
    weekdayAndDay(day),
    if (openCount > 0) _openText(openCount),
    // Today's app says `1 atrasadas`.
    if (lateCount > 0) '$lateCount atrasada${lateCount == 1 ? '' : 's'}',
  ].join(', ');
}

/// What the screen reader says of [day] in the calendar of a month, with what
/// [mark] counts there.
String monthDayLabel(Day day, DayMark? mark) {
  final openCount = mark?.openCount ?? 0;
  return [dayAndMonth(day), if (openCount > 0) _openText(openCount)].join(', ');
}

/// What the screen reader says of the date of the open [day].
String openDateLabel(Day day, {required bool isToday}) {
  final date = '${weekdayAndDay(day)} de ${day.year}';
  return isToday ? '$date, hoje' : date;
}

/// What the screen reader says of the bar of the progress of a day.
String progressLabel(DayProgress progress) {
  final DayProgress(:done, :doing, :total) = progress;
  // Today's app says `1 feitas`.
  final finished = done == 1 ? 'feita' : 'feitas';
  return '$done $finished e $doing em progresso, de $total';
}

/// What the screen reader says of [day] without its year, as
/// `quinta-feira, 24 de dezembro`.
String weekdayAndDay(Day day) {
  return '${weekdayLong(day.weekday)}, ${dayAndMonth(day)}';
}

String _openText(int count) => '$count em aberto';
