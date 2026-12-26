import 'package:terminasks/domain/calendar/calendar_names.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/calendar/day_text.dart';
import 'package:terminasks/domain/shared/write_failure/write_failure.dart';
import 'package:terminasks/domain/tasks/task.dart';
import 'package:terminasks/domain/tasks/task_status.dart';
import 'package:terminasks/domain/tasks/task_times.dart';

/// Said when the tasks could not be read.
const String readFailureText = 'não deu para ler as tarefas agora.';

/// Said when a change took a task out of what the filter shows.
const String leftFilterText = 'fora do filtro: a tarefa saiu da vista';

/// Said when a new task is not among what the filter shows.
const String createdOutsideFilterText = 'criada, mas fora do filtro de agora';

/// Said when a task was deleted.
const String deletedText = 'tarefa excluída';

/// Said when a task was dropped in the agenda on a day that is gone.
const String droppedOnPastDayText =
    'esse dia já passou: a tarefa foi para o atraso de hoje';

/// Said when the person does not confirm that a task is to be deleted.
const String deletionCancelledText = 'cancelado';

/// Asks whether to delete [task], as `excluir "Comprar pão"? s confirma, outra
/// tecla cancela`. Of a routine, it says that only this day goes.
String deleteQuestionText(Task task) {
  final where = task.isRoutine ? ' só deste dia' : '';
  return 'excluir "${task.title}"$where? s confirma, outra tecla cancela';
}

/// Says that a new task went to [day], which is not the one on screen. It
/// always tells the date, today too.
String createdNotice(Day day) => 'tarefa marcada para ${noticeDate(day)}';

/// Says that a command created the task with this [title].
String createdByCommandText(String title) => 'criada: $title';

/// Says that an edited task is now on [day], which is not the one on screen.
String movedByEditNotice(Day day) => 'tarefa movida para ${noticeDate(day)}';

/// Where the change from [before] to [after] took the task, as `movida: foi
/// para hoje`, or null when it stays in [openDay].
String? landingNotice(
  Task before,
  Task after, {
  required Day openDay,
  required Day today,
}) {
  if (after.day == openDay) {
    return null;
  }
  final where = after.day == today ? 'hoje' : noticeDate(after.day);
  if (after.status == TaskStatus.done) {
    return 'concluída: está no feito de $where';
  }
  return before.status == TaskStatus.done
      ? 'reaberta: foi para $where'
      : 'movida: foi para $where';
}

/// Says that the day turned and took [count] tasks to the late ones.
String rolloverNotice(int count) {
  return count == 1
      ? 'virou o dia: 1 tarefa foi para atrasado'
      : 'virou o dia: $count tarefas foram para atrasado';
}

/// Why a change was not saved.
String writeFailureText(WriteFailure failure) {
  return failure.isDiskFull
      ? 'sem espaço no disco; a mudança foi desfeita'
      : 'o banco recusou a gravação; a mudança foi desfeita';
}

/// What a screen reader says when [task] changes its column, as `Comprar pão:
/// Fazendo.`
String movedAnnouncement(Task task) {
  final column = task.status.label;
  return '${task.title}: ${column[0].toUpperCase()}${column.substring(1)}.';
}

/// What a screen reader says when [task] is dropped in the agenda on [day], at
/// [times], as `Comprar pão: sexta-feira, das 14:00 às 15:00.`
String rescheduledAnnouncement(
  Task task, {
  required Day day,
  required TaskTimes times,
}) {
  final where = weekdayLong(day.weekday);
  final TaskTimes(:start, :end) = times;
  return '${task.title}: $where, das $start às $end.';
}
