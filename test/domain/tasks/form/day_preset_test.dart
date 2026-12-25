import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/clock_time.dart';
import 'package:terminasks/domain/tasks/form/day_preset.dart';
import 'package:terminasks/domain/tasks/task_times.dart';

void main() {
  for (final (preset, label, hint) in [
    (DayPreset.any, 'qualquer momento', '08:00 às 23:59'),
    (DayPreset.office, 'expediente', '09:00 às 17:00'),
    (DayPreset.morning, 'manhã', '08:00 às 12:00'),
    (DayPreset.afternoon, 'tarde', '13:00 às 18:00'),
    (DayPreset.evening, 'noite', '18:00 às 22:00'),
  ]) {
    test('$label goes from $hint', () {
      expect(preset.label, label);
      expect(preset.hint, hint);
      expect(presetOf(preset.start, preset.end), preset);
    });
  }

  test('the presets come in the order in which the form offers them', () {
    expect(DayPreset.values, [
      DayPreset.any,
      DayPreset.office,
      DayPreset.morning,
      DayPreset.afternoon,
      DayPreset.evening,
    ]);
  });

  test('any moment has the hours of a task with no set hour', () {
    final times = TaskTimes(DayPreset.any.start, DayPreset.any.end);

    expect(times, TaskTimes.anyTime);
  });

  test('other hours, or half of them, make no preset', () {
    expect(presetOf(ClockTime(9, 0), ClockTime(18, 0)), isNull);
    expect(presetOf(null, ClockTime(17, 0)), isNull);
    expect(presetOf(ClockTime(9, 0), null), isNull);
    expect(presetOf(null, null), isNull);
  });
}
