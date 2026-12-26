import 'package:terminasks/domain/calendar/calendar_names.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/calendar/day_text.dart';

/// The day of a copy as the panel writes it on [today]: `hoje`, `ontem`,
/// `ter 22/12`, or `ter 23/12/2025` in another year. At most 14 characters.
String backupDayText(Day day, {required Day today}) {
  final ago = day.daysUntil(today);
  if (ago == 0) {
    return 'hoje';
  }
  if (ago == 1) {
    return 'ontem';
  }
  final year = day.year == today.year ? '' : '/${day.year}';
  return '${weekdayShort(day.weekday)} ${dayMonthDigits(day)}$year';
}
