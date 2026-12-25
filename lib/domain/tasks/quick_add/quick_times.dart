import 'package:terminasks/domain/calendar/clock_time.dart';
import 'package:terminasks/domain/shared/plain_text/plain_text.dart';
import 'package:terminasks/domain/tasks/form/day_preset.dart';
import 'package:terminasks/domain/tasks/form/typed_time.dart';
import 'package:terminasks/domain/tasks/task_times.dart';

// Stricter than the field of the form, which takes `1430` and `14.30` too.
final RegExp _clock = RegExp(r'^\d{1,2}([:h](\d{2})?)?$');

/// The fewest letters that name a [DayPreset].
const int _shortestPresetStart = 2;

/// The hours written in [typed], what comes after the `@`: a time, as `9h30`,
/// which lasts one hour; a block, as `14-15:30`; or the start of the name of a
/// [DayPreset]. Null when it is none of them.
TaskTimes? readQuickTimes(String typed) {
  final written = plainText(typed);
  final preset = _presetStartingWith(written);
  if (preset != null) {
    return TaskTimes(preset.start, preset.end);
  }
  final ends = written.split('-');
  final start = _readClock(ends.first);
  if (start == null || ends.length > 2) {
    return null;
  }
  if (ends.length == 1) {
    return TaskTimes(start, null);
  }
  final end = _readClock(ends.last);
  return end != null && start.isBefore(end) ? TaskTimes(start, end) : null;
}

DayPreset? _presetStartingWith(String written) {
  if (written.length < _shortestPresetStart) {
    return null;
  }
  return DayPreset.values
      .where((preset) => plainText(preset.label).startsWith(written))
      .firstOrNull;
}

ClockTime? _readClock(String written) {
  return _clock.hasMatch(written) ? parseTypedTime(written) : null;
}
