import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/calendar/day_text.dart';
import 'package:terminasks/domain/shared/write_failure/write_failure.dart';
import 'package:terminasks/domain/tasks/task.dart';
import 'package:terminasks/domain/tasks/task_status.dart';

/// Said when the tasks could not be read.
const String readFailureText = 'não deu para ler as tarefas agora.';

/// Said when a change took a task out of what the filter shows.
const String leftFilterText = 'fora do filtro: a tarefa saiu da vista';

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
