import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/data/tasks/tasks_repository_provider.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/shared/write_failure/write_failure.dart';
import 'package:terminasks/domain/tasks/task.dart';
import 'package:terminasks/ui/board/actions/write_in_queue.dart';
import 'package:terminasks/ui/board/day/today_provider.dart';

/// What came of the turn of a day: the tasks that it [moved] to the late ones,
/// or the [failure] for which it moved none.
typedef RollOver = ({List<Task> moved, WriteFailure? failure});

/// Takes what is open in the days before [today] to its late ones, in the queue
/// of writes, and makes it the day it is.
///
/// Today changes in the same turn of the queue, and also when nothing could be
/// saved: what the queue does next is already of the new day.
Future<RollOver> rollOverTo(Ref ref, Day today) async {
  var moved = const <Task>[];
  final failure = await writeInQueue(ref, () async {
    try {
      moved = await ref.read(tasksRepositoryProvider).rollOverTo(today);
    } finally {
      if (ref.mounted) {
        ref.read(todayProvider.notifier).turnTo(today);
      }
    }
  });
  return (moved: moved, failure: failure);
}
