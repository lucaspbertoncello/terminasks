import 'package:terminasks/domain/calendar/calendar_names.dart';
import 'package:terminasks/domain/categories/category.dart';
import 'package:terminasks/domain/tasks/due/due_kind.dart';
import 'package:terminasks/domain/tasks/due/due_text.dart';
import 'package:terminasks/domain/tasks/due/fuse.dart';
import 'package:terminasks/domain/tasks/form/day_preset.dart';
import 'package:terminasks/domain/tasks/task.dart';

/// What a screen reader says of the card of [task] at [now], with its
/// [category], or null when it has none.
String taskLabel(
  Task task, {
  required DateTime now,
  required Category? category,
}) {
  final kind = dueKind(task, now: now);
  final fuse = Fuse.of(task, now: now);
  return [
    '${task.title}.',
    if (task.isRoutine) 'Tarefa fixa.',
    if (category != null) '${category.name}.',
    'Prioridade ${task.priority.label}.',
    kind == DueKind.done
        ? 'Concluída.'
        : 'Horário ${_spokenDue(task, kind, now)}.',
    if (fuse != null && fuse.spoken.isNotEmpty) fuse.spoken,
  ].join(' ');
}

String _spokenDue(Task task, DueKind kind, DateTime now) {
  final (start, end) = (task.startTime, task.endTime);
  return switch (kind) {
    DueKind.skipped => 'pulada',
    DueKind.late => [
      task.hasNoTime
          ? 'era de ${_spokenDueDay(task)}'
          : 'venceu ${_spokenDueDay(task)}, $end',
      ?delayText(task, now: now),
    ].join(', '),
    _ when task.hasNoTime => '$anyTimeLabel do dia',
    DueKind.over => 'terminou às $end',
    _ => start == null ? '$end' : 'das $start às $end',
  };
}

String _spokenDueDay(Task task) {
  return '${weekdayShort(task.dueDay.weekday)} ${task.dueDay.dayOfMonth}';
}
