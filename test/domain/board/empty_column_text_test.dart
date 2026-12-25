import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/board/empty_column_text.dart';
import 'package:terminasks/domain/tasks/task_status.dart';

const Map<TaskStatus, String> _texts = {
  TaskStatus.late:
      'nada atrasado. o que vencer sem ser feito chega aqui no dia seguinte.',
  TaskStatus.todo: 'nada planejado. aperte n para criar.',
  TaskStatus.doing: 'arraste para cá, ou shift + → numa tarefa.',
  TaskStatus.done: 'o que você concluir aparece aqui.',
};

void main() {
  for (final status in TaskStatus.values) {
    test('the empty column of ${status.code} says what to do', () {
      expect(emptyColumnText(status, isFiltered: false), _texts[status]);
    });

    test('with a filter, the empty column of ${status.code} blames it', () {
      expect(
        emptyColumnText(status, isFiltered: true),
        'nada aqui com esse filtro.',
      );
    });
  }
}
