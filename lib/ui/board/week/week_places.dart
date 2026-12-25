import 'package:terminasks/domain/calendar/day.dart';

/// What the place of the button of the week before is called.
const String previousWeekPlace = 'week:previous';

/// What the place of the button of the week after is called.
const String nextWeekPlace = 'week:next';

/// What the place of the tab of [day] is called.
String placeOfDay(Day day) => 'day:${day.code}';

/// The place that leads to [day] when the week of [openDay] is the one that is
/// shown: its tab or, from another week, the button of its side.
String placeTowards(Day day, {required Day openDay}) {
  if (day.weekStart == openDay.weekStart) {
    return placeOfDay(day);
  }
  return day.isAfter(openDay) ? nextWeekPlace : previousWeekPlace;
}
