import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/shared/write_failure/write_failure.dart';
import 'package:terminasks/domain/tasks/task.dart';
import 'package:terminasks/ui/board/actions/write_in_queue.dart';
import 'package:terminasks/ui/board/day/open_day_provider.dart';

/// Saves a task by [save], in the queue of writes, and has [land] tell where it
/// went, given the day that was open when the person acted.
///
/// Gives why it was not saved, or null when it was or when there was none.
Future<WriteFailure?> saveAndLand(
  Ref ref,
  Future<Task?> Function() save,
  void Function(Task task, Day openDay) land,
) async {
  // Another day may open before the write ends.
  final openDay = ref.read(openDayProvider);
  Task? saved;
  final failure = await writeInQueue(ref, () async => saved = await save());
  final task = saved;
  if (task != null && ref.mounted) {
    land(task, openDay);
  }
  return failure;
}
