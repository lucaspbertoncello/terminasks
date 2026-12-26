import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/calendar/day_text.dart';
import 'package:terminasks/domain/routines/routine_part.dart';
import 'package:terminasks/domain/routines/weekdays.dart';
import 'package:terminasks/domain/tasks/notice/task_notices.dart';
import 'package:terminasks/domain/tasks/task.dart';

/// Said when a change went to a routine from the open day on.
const String savedOnAllText = 'salvo em todos';

/// Said when a change went to a routine from a day that is gone, which stays as
/// it was.
const String savedOnAllFromTodayText = '$savedOnAllText, de hoje em diante';

/// Said when a change went to a single day of a routine.
const String savedOnlyThisDayText = 'salvo só neste dia';

/// Said when a routine lost a single day.
const String removedOnlyThisDayText = 'removida só deste dia';

/// Said when a routine stopped.
const String routineStoppedText = 'a tarefa fixa parou de repetir';

/// Said when a routine stopped from the list of them.
const String stoppedFromListText = 'tarefa fixa parada';

/// Said when a routine stopped and the open day kept an ordinary task.
const String repetitionEndedText =
    'a repetição parou; este dia ficou como tarefa normal';

/// Said when the days to repeat on are to be chosen and none is marked.
const String missingDaysText = 'escolha pelo menos um dia para repetir';

/// Says that a routine was created with [part], and since when, if it is still
/// to start: `tarefa fixa criada: seg, qua, sex, a partir de sáb 26`.
String routineCreatedNotice(RoutinePart part, {required Day today}) {
  final created = _created(part.content.weekdays);
  final since = part.sinceDay;
  if (!since.isAfter(today)) {
    return created;
  }
  return '$created, a partir de ${shortDay(since)}';
}

/// Says that an ordinary task became the first of a routine on [weekdays].
String becameRoutineNotice(Weekdays weekdays) {
  return 'virou tarefa fixa: ${weekdays.text}';
}

/// Says that a routine on [weekdays] was created from an ordinary task that is
/// not one of its days.
String routineCreatedApartNotice(Weekdays weekdays) {
  return '${_created(weekdays)}; esta continua como tarefa normal';
}

/// Says that [task] was deleted: the one of a routine, only from its day.
String deletedNotice(Task task) {
  return task.isRoutine ? removedOnlyThisDayText : deletedText;
}

String _created(Weekdays weekdays) => 'tarefa fixa criada: ${weekdays.text}';
