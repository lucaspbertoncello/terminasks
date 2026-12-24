import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/tasks/task_status.dart';

void main() {
  test('follows the order of the columns, each with its code and label', () {
    expect(TaskStatus.values.map((status) => (status.code, status.label)), [
      ('late', 'atrasado'),
      ('todo', 'a fazer'),
      ('doing', 'fazendo'),
      ('done', 'feito'),
    ]);
  });

  for (final (status, next, previous) in [
    (TaskStatus.late, TaskStatus.doing, null),
    (TaskStatus.todo, TaskStatus.doing, null),
    (TaskStatus.doing, TaskStatus.done, TaskStatus.todo),
    (TaskStatus.done, null, TaskStatus.doing),
  ]) {
    test('${status.code} goes on to ${next?.code}', () {
      expect(status.next, next);
    });

    test('${status.code} goes back to ${previous?.code}', () {
      expect(status.previous, previous);
    });
  }
}
