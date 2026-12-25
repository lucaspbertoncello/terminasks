import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/routines/routine_content.dart';

/// A stretch of days of a routine, with what it asks for in them.
final class RoutinePart {
  /// Creates the part.
  const RoutinePart({
    required this.id,
    required this.routineId,
    required this.sinceDay,
    required this.untilDay,
    required this.content,
  });

  /// What tells this part from the others.
  final String id;

  /// The routine it is a part of.
  final String routineId;

  /// The first day of the stretch.
  final Day sinceDay;

  /// The last day of the stretch, or null when it has no end.
  final Day? untilDay;

  /// What the routine asks for in the stretch.
  final RoutineContent content;

  /// Whether the stretch is over before [day].
  bool endsBefore(Day day) {
    final last = untilDay;
    return last != null && last.isBefore(day);
  }

  /// Whether [day] is inside the stretch, both ends counting.
  bool covers(Day day) => !day.isBefore(sinceDay) && !endsBefore(day);

  /// Whether the routine falls on [day] because of this part.
  bool fallsOn(Day day) {
    return covers(day) && content.weekdays.contains(day.weekday);
  }

  /// This part with the given fields changed.
  ///
  /// The end comes as a function, so that `() => null` takes it away.
  RoutinePart copyWith({Day? Function()? untilDay, RoutineContent? content}) {
    return RoutinePart(
      id: id,
      routineId: routineId,
      sinceDay: sinceDay,
      untilDay: untilDay == null ? this.untilDay : untilDay(),
      content: content ?? this.content,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is RoutinePart &&
      other.id == id &&
      other.routineId == routineId &&
      other.sinceDay == sinceDay &&
      other.untilDay == untilDay &&
      other.content == content;

  @override
  int get hashCode => Object.hash(id, routineId, sinceDay, untilDay, content);

  @override
  String toString() =>
      'RoutinePart(id: $id, routineId: $routineId, sinceDay: $sinceDay, '
      'untilDay: $untilDay, content: $content)';
}
