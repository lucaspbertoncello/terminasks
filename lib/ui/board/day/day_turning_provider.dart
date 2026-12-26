import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/ui/board/day/day_turn_motion.dart';

/// Whether the day is turning on the screen: the keys, the form, the view and
/// the drags wait until it is not.
final NotifierProvider<DayTurningNotifier, bool> dayTurningProvider =
    NotifierProvider(DayTurningNotifier.new);

/// Holds whether the day is turning, and the stage that moves its cards. Who
/// turns the day is `DayTurn`.
class DayTurningNotifier extends Notifier<bool> {
  DayTurnMotion? _motion;

  @override
  bool build() => false;

  /// The day begins to turn on the screen.
  void begin() => state = true;

  /// The turn is over, also one that never began on the screen.
  void end() => state = false;

  /// The stage that is on the screen now, or null when none is. It may leave in
  /// the middle of a turn.
  DayTurnMotion? motion() => _motion;

  /// The stage [motion] is on the screen.
  void attach(DayTurnMotion motion) => _motion = motion;

  /// The stage [motion] leaves the screen. Another one may already be there.
  void detach(DayTurnMotion motion) {
    if (identical(_motion, motion)) {
      _motion = null;
    }
  }
}
