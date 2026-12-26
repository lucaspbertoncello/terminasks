import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/domain/tasks/task.dart';

/// A task on its way to another column or to another day: how it was saved
/// [before], how it will be [after], and the [number] that tells this trip from
/// another one of the task.
typedef TaskTrip = ({int number, Task before, Task after});

/// The trips under way, by the ids of their tasks.
///
/// Who moves a task starts its trip before saving it, which is how the board
/// tells a card that flies from one that an edit took to another place. While
/// it lasts, the task passes the filter.
final NotifierProvider<TaskTripsNotifier, Map<String, TaskTrip>>
taskTripsProvider = NotifierProvider(TaskTripsNotifier.new);

/// Starts and ends the trips.
class TaskTripsNotifier extends Notifier<Map<String, TaskTrip>> {
  int _lastNumber = 0;

  @override
  Map<String, TaskTrip> build() => const {};

  /// Starts the trip that takes the task from how it is saved, [before], to
  /// [after], in place of another one of the same task, and gives its number.
  ///
  /// The board may be behind the database: a card that only now comes to show
  /// [before] is still waiting for the write of this trip.
  int start({required Task before, required Task after}) {
    final number = ++_lastNumber;
    state = {
      ...state,
      after.id: (number: number, before: before, after: after),
    };
    return number;
  }

  /// Ends the trip [number] of the task [id]. It does nothing when that one is
  /// over, also when another one began since or the app is gone.
  void end(String id, int number) {
    if (ref.mounted && state[id]?.number == number) {
      state = {...state}..remove(id);
    }
  }

  /// Ends every trip. It does nothing when the app is gone.
  void endAll() {
    if (ref.mounted && state.isNotEmpty) {
      state = const {};
    }
  }
}
