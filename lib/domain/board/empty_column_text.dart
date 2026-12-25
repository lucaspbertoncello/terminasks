import 'package:terminasks/domain/tasks/task_status.dart';

/// What the column of [status] says when it has nothing to show.
///
/// With [isFiltered], the filter may be what left it empty.
String emptyColumnText(TaskStatus status, {required bool isFiltered}) {
  if (isFiltered) {
    return 'nada aqui com esse filtro.';
  }
  return switch (status) {
    TaskStatus.late =>
      'nada atrasado. o que vencer sem ser feito chega aqui no dia seguinte.',
    TaskStatus.todo => 'nada planejado. aperte n para criar.',
    TaskStatus.doing => 'arraste para cá, ou shift + → numa tarefa.',
    TaskStatus.done => 'o que você concluir aparece aqui.',
  };
}
