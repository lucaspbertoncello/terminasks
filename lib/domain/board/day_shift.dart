import 'package:terminasks/domain/calendar/clock_time.dart';
import 'package:terminasks/domain/tasks/form/day_preset.dart';
import 'package:terminasks/domain/tasks/task.dart';

final ClockTime _noon = ClockTime(12, 0);
final ClockTime _nightfall = ClockTime(18, 0);

/// The part of the day a task is worked on, in the order of the day.
enum DayShift {
  /// Before noon.
  morning(code: 'morning', label: 'manhã'),

  /// From noon to 18:00.
  afternoon(code: 'afternoon', label: 'tarde'),

  /// From 18:00 on.
  evening(code: 'evening', label: 'noite'),

  /// With no set hour.
  any(code: 'any', label: anyTimeLabel);

  const DayShift({required this.code, required this.label});

  /// What is saved for this shift.
  final String code;

  /// The name of this shift on screen.
  final String label;
}

/// The time [task] is worked on: its start, or its end when it has none.
ClockTime workTimeOf(Task task) => task.startTime ?? task.endTime;

/// The shift of [task], by the time it is worked on.
DayShift shiftOf(Task task) {
  if (task.hasNoTime) {
    return DayShift.any;
  }
  final time = workTimeOf(task);
  if (time.isBefore(_noon)) {
    return DayShift.morning;
  }
  return time.isBefore(_nightfall) ? DayShift.afternoon : DayShift.evening;
}
