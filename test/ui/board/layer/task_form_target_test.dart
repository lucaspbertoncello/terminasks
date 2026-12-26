import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/board/layer/task_form_target.dart';

// Built on the spot: two constants with the same values are the same object.
NewTaskTarget _newTask({bool isRepeated = false}) {
  return NewTaskTarget(isRepeated: isRepeated);
}

TaskTarget _task(String id) => TaskTarget(id);

RoutineTarget _routine(String id) => RoutineTarget(id);

void main() {
  for (final build in <TaskFormTarget Function()>[
    _newTask,
    () => _newTask(isRepeated: true),
    () => _task('a'),
    () => _task('b'),
    () => _routine('a'),
    () => _routine('b'),
  ]) {
    test('${build()} is equal to another one alike', () {
      expect(build(), isNot(same(build())));
      expect(build(), build());
      expect(build().hashCode, build().hashCode);
    });
  }

  test('no two of them that open different forms are equal', () {
    final targets = {
      _newTask(),
      _newTask(isRepeated: true),
      _task('a'),
      _task('b'),
      _routine('a'),
      _routine('b'),
    };

    expect(targets, hasLength(6));
    expect({for (final target in targets) '$target'}, hasLength(6));
  });
}
