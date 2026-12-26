import 'package:terminasks/domain/calendar/day.dart';

/// What the stage of the board does for the day that turns.
///
/// It hands itself over when it is mounted, and takes itself back when it
/// leaves. What it was asked then ends at once, as it does when nobody would
/// see it.
abstract interface class DayTurnMotion {
  /// Takes the cards of the tasks [ids] to the tab of the day [to], and ends
  /// when the last one gets there. They are not seen again before another day
  /// opens.
  Future<void> leave(List<String> ids, {required Day to});

  /// Brings the cards of the tasks [ids] from the tab of the day that is about
  /// to open, and ends when the last one is in its place.
  ///
  /// It is asked before that day opens: the cards are born unseen.
  Future<void> arrive(List<String> ids);
}
