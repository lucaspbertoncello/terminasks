import 'package:terminasks/domain/calendar/clock_time.dart';

final RegExp _notDigitOrColon = RegExp(r'[^\d:]');

// The hour, and then the minutes: after a colon, or as the last two digits.
final RegExp _typed = RegExp(r'^(\d{1,2})(?::(\d{1,2})?|(\d{2}))?$');

/// The time typed in [text], as `14`, `9h30`, `1430` or `14:30`; null when it
/// is not one.
///
/// What is neither a digit nor a colon is ignored, so `14.30` is 14:30.
ClockTime? parseTypedTime(String text) {
  final kept = text
      .toLowerCase()
      .replaceFirst('h', ':')
      .replaceAll(_notDigitOrColon, '');
  final match = _typed.firstMatch(kept);
  if (match == null) {
    return null;
  }
  final hour = '${match[1]}'.padLeft(2, '0');
  final minute = (match[2] ?? match[3] ?? '').padLeft(2, '0');
  return ClockTime.tryParse('$hour:$minute');
}
