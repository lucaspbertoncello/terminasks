import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/routines/routine_content.dart';
import 'package:terminasks/domain/routines/routine_part.dart';

/// The day from which on a change counts: [openDay], and never one that is
/// gone.
Day routineCut(Day openDay, {required Day today}) {
  return openDay.isAfter(today) ? openDay : today;
}

/// The [parts] of a routine once it asks for [content] from [cut] on.
///
/// The part under way ends the day before, and a new one, [newPartId], goes on
/// to the end that it had. A part that starts on the cut or after it changes in
/// place, and one that was over stays as it is.
List<RoutinePart> editedParts(
  List<RoutinePart> parts, {
  required Day cut,
  required RoutineContent content,
  required String newPartId,
}) {
  return [
    for (final part in parts)
      if (_isOver(part, cut))
        part
      else if (!part.sinceDay.isBefore(cut))
        part.copyWith(content: content)
      else ...[
        _endedBefore(part, cut),
        RoutinePart(
          id: newPartId,
          routineId: part.routineId,
          sinceDay: cut,
          untilDay: part.untilDay,
          content: content,
        ),
      ],
  ];
}

/// The [parts] of a routine once it stops on [cut].
///
/// The part under way ends the day before. One that starts on the cut or after
/// it goes away, and one that was over stays as it is.
List<RoutinePart> stoppedParts(List<RoutinePart> parts, {required Day cut}) {
  return [
    for (final part in parts)
      if (_isOver(part, cut))
        part
      else if (part.sinceDay.isBefore(cut))
        _endedBefore(part, cut),
  ];
}

/// Whether some of the [parts] of a routine ends on [cut] or after it, or never
/// ends.
bool routineGoesOn(List<RoutinePart> parts, {required Day cut}) {
  return parts.any((part) => !_isOver(part, cut));
}

bool _isOver(RoutinePart part, Day cut) {
  final last = part.untilDay;
  return last != null && last.isBefore(cut);
}

RoutinePart _endedBefore(RoutinePart part, Day cut) {
  return part.copyWith(untilDay: () => cut.addDays(-1));
}
