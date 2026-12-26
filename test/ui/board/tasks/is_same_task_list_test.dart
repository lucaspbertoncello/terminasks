import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/tasks/task.dart';
import 'package:terminasks/ui/board/tasks/is_same_task_list.dart';

import '../../../support/tasks/sample_task.dart';

AsyncValue<List<Task>> _listOf(List<String> ids) {
  return AsyncData([for (final id in ids) sampleTask(id: id)]);
}

void main() {
  test('two lists with equal tasks in the same order are the same', () {
    expect(isSameTaskList(_listOf(['a', 'b']), _listOf(['a', 'b'])), isTrue);
    expect(isSameTaskList(_listOf(['a', 'b']), _listOf(['b', 'a'])), isFalse);
    expect(isSameTaskList(_listOf(['a', 'b']), _listOf(['a'])), isFalse);
  });

  test('the same list after a failure, or while it loads, is news', () {
    final list = _listOf(['a']);

    expect(
      isSameTaskList(AsyncError(Exception('locked'), StackTrace.empty), list),
      isFalse,
    );
    expect(isSameTaskList(const AsyncLoading(), list), isFalse);
    expect(isSameTaskList(list, const AsyncLoading()), isFalse);
  });
}
