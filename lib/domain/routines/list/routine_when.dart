import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/calendar/day_text.dart';
import 'package:terminasks/domain/calendar/hours_text.dart';
import 'package:terminasks/domain/routines/list/listed_routines.dart';
import 'package:terminasks/domain/tasks/form/day_preset.dart';

/// When [routine] happens, as `sáb e dom · 06:00–07:00 · começa 28/12`: its
/// days, its hours and, of the days after [today], the one it starts on and the
/// one of its next change.
String routineWhen(ListedRoutine routine, {required Day today}) {
  final (:part, :changesOn) = routine;
  final content = part.content;
  return [
    content.weekdays.text,
    if (content.hasNoTime)
      anyTimeLabel
    else
      hoursText(content.startTime, content.endTime),
    if (part.sinceDay.isAfter(today)) 'começa ${dayMonthDigits(part.sinceDay)}',
    if (changesOn != null) 'muda em ${dayMonthDigits(changesOn)}',
  ].join(' · ');
}
