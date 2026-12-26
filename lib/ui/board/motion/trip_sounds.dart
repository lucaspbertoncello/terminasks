import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/domain/board/board_columns.dart';
import 'package:terminasks/domain/tasks/task.dart';
import 'package:terminasks/ui/board/actions/change_sounds.dart';
import 'package:terminasks/ui/board/drag/card_drag.dart';
import 'package:terminasks/ui/board/motion/board_picture.dart';
import 'package:terminasks/ui/board/motion/card_flights_provider.dart';
import 'package:terminasks/ui/board/motion/task_trips_provider.dart';
import 'package:terminasks/ui/sound/app_sound.dart';
import 'package:terminasks/ui/sound/play_sound_provider.dart';

/// What is heard of the tasks on a trip, as the stage of the board shows them:
/// one that flies to another column is heard as it takes off and as it lands,
/// and what does not fly there is heard at once.
class TripSounds {
  /// Creates them for the stage of [_ref].
  TripSounds(this._ref);

  final WidgetRef _ref;

  /// The stage went from [before] to [after], and what flies there took off.
  ///
  /// Another day that opens is not a change of its tasks, and a card that was
  /// dropped is already in its new column in [before].
  void depart(BoardPicture before, BoardPicture after) {
    if (after.day != before.day || after.columns == null) {
      return;
    }
    for (final MapEntry(key: id, value: trip)
        in _ref.read(taskTripsProvider).entries) {
      final old = taskIn(before.columns ?? const [], id);
      final now = taskIn(after.columns ?? const [], id);
      // The filter may hide it, or it may be on another day.
      final arrived = now ?? trip.after;
      if (old == null || old.status == arrived.status) {
        continue;
      }
      if (now == null && arrived.day != after.day) {
        // It is heard as it leaves, and its way to the other day is mute.
        land(old, arrived);
        continue;
      }
      _ref.read(playSoundProvider)(AppSound.fly);
      if (!_isFlying(id)) {
        land(old, arrived);
      }
    }
  }

  /// The task [before] got to its new column, where it is as in [after].
  void land(Task before, Task after) {
    changeSounds(
      before: before,
      after: after,
      otherwise: AppSound.drop,
    ).forEach(_ref.read(playSoundProvider));
  }

  /// The card of [last] was dropped, its copy landed and the board has it as it
  /// was [saved]. In the column it came from, the drag itself was heard.
  void drop(CardDrag last, Task saved) {
    if (last.over == last.task.status) {
      return;
    }
    final trip = _ref.read(taskTripsProvider)[saved.id];
    land(trip?.before ?? last.task, saved);
  }

  bool _isFlying(String id) {
    return _ref.read(cardFlightsProvider).any((flight) => flight.task.id == id);
  }
}
