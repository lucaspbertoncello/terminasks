import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/data/tasks/tasks_repository_provider.dart';
import 'package:terminasks/domain/tasks/task.dart';
import 'package:terminasks/ui/board/actions/lands_on_board.dart';
import 'package:terminasks/ui/board/motion/task_trips_provider.dart';

/// Saves [after] in the place of [before], which begins its trip. A write that
/// is refused ends it.
///
/// With another view than the board on screen it only saves: no card flies
/// there, and nobody would end the trip.
Future<void> saveOnTrip(Ref ref, Task before, Task after) async {
  final tasks = ref.read(tasksRepositoryProvider);
  if (!landsOnBoard(ref)) {
    return tasks.save(after);
  }
  final trips = ref.read(taskTripsProvider.notifier);
  final number = trips.start(before: before, after: after);
  try {
    await tasks.save(after);
  } on Object {
    trips.end(after.id, number);
    rethrow;
  }
}
