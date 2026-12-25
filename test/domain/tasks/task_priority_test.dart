import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/tasks/task_priority.dart';

void main() {
  test('has four levels, each with its label', () {
    expect(
      TaskPriority.values.map((priority) => (priority.level, priority.label)),
      [(1, 'baixa'), (2, 'média'), (3, 'alta'), (4, 'extreme')],
    );
  });

  test('is found by the level it was saved as', () {
    for (final priority in TaskPriority.values) {
      expect(TaskPriority.ofLevel(priority.level), priority);
    }
    expect(() => TaskPriority.ofLevel(5), throwsStateError);
  });
}
