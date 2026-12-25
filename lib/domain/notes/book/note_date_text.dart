import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/calendar/day_text.dart';

/// When a note last changed, as the list tells it: `hoje`, or the day as
/// `23/12`, by the clock of the machine.
String noteDateText(DateTime changedAt, {required Day today}) {
  final day = Day.of(changedAt.toLocal());
  return day == today ? 'hoje' : dayMonthDigits(day);
}
