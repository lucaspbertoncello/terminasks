import 'dart:async';

import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/ui/board/day/day_turn_motion.dart';

/// A stage that writes down what the turn of the day asks of it, and ends each
/// movement when the test says so.
final class FakeTurnMotion implements DayTurnMotion {
  /// Creates the stage. It tells [onAsked] what it is asked, as it is asked.
  FakeTurnMotion({this.onAsked});

  /// Hears `leave` and `arrive`.
  final void Function(String name)? onAsked;

  /// The ids that were to leave, and the day they were to go to.
  ({List<String> ids, Day to})? left;

  /// The ids that were to arrive.
  List<String>? arrived;

  final Completer<void> _leaving = Completer<void>();
  final Completer<void> _arriving = Completer<void>();

  /// The cards that left got there.
  void endLeaving() => _leaving.complete();

  /// The cards that came are in their places.
  void endArriving() => _arriving.complete();

  @override
  Future<void> leave(List<String> ids, {required Day to}) {
    left = (ids: ids, to: to);
    onAsked?.call('leave');
    return _leaving.future;
  }

  @override
  Future<void> arrive(List<String> ids) {
    arrived = ids;
    onAsked?.call('arrive');
    return _arriving.future;
  }
}
