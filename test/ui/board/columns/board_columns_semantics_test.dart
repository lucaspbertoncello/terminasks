import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/tasks/task_status.dart';

import '../../../support/pump/pump_columns.dart';
import '../../../support/tasks/tasks_in.dart';

void main() {
  testWidgets('each column is read whole before the next: its name, its count '
      'and what it has', (tester) async {
    await pumpBoardColumns(
      tester,
      testBoard(testColumns(tasks: tasksIn([TaskStatus.todo]))),
    );

    final labels = tester.semantics
        .simulatedAccessibilityTraversal()
        .map((node) => node.label)
        .where((label) => label.isNotEmpty)
        .toList();
    expect(labels, [
      'a fazer',
      '1 tarefa',
      startsWith('Regar as plantas'),
      'concluir: Regar as plantas',
      'mover para fazendo',
      'fazendo',
      '0 tarefas',
      'arraste para cá, ou shift + → numa tarefa.',
      'feito',
      '0 tarefas',
      'o que você concluir aparece aqui.',
    ]);
  });

  testWidgets('the name of a column is a heading', (tester) async {
    await pumpBoardColumns(tester, testBoard(testColumns(tasks: const [])));

    expect(
      find.semantics.byLabel('fazendo'),
      isSemantics(label: 'fazendo', isHeader: true),
    );
  });
}
