import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/domain/tasks/task.dart';

/// Whether [next] has the same tasks that were read in [previous], and so is no
/// news.
///
/// The database gives a new list after any write in the tasks. One that comes
/// after a failure, or after a wait, is news whatever it has.
bool isSameTaskList(
  AsyncValue<List<Task>> previous,
  AsyncValue<List<Task>> next,
) {
  return previous is AsyncData<List<Task>> &&
      next is AsyncData<List<Task>> &&
      listEquals(previous.value, next.value);
}
