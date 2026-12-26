import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/tasks/task.dart';
import 'package:terminasks/ui/board/actions/task_change.dart';

import '../../../support/tasks/sample_task.dart';

void main() {
  final Task held = sampleTask().copyWith(title: 'held');
  final Task before = sampleTask().copyWith(title: 'before');
  final Task after = sampleTask().copyWith(title: 'after');
  final TaskChange change = (before: before, after: after);

  for (final (name, shown, isOld) in [
    ('the task as the screen had it', held, true),
    ('the task as the database had it', before, true),
    ('the task as it was saved', after, false),
    ('the task as something else changed it', sampleTask(), false),
    ('no task', null, false),
  ]) {
    test('$name is ${isOld ? 'still' : 'not'} the old one', () {
      expect(isStillOld(change, held: held, shown: shown), isOld);
    });
  }

  test('what was saved is not old when it is what the screen already had', () {
    expect(isStillOld(change, held: after, shown: after.copyWith()), isFalse);
  });
}
