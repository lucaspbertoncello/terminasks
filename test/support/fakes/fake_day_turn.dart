import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/ui/board/day/day_turn_provider.dart';

/// A day that is turning on the screen until the test ends it, whatever the
/// clock says.
final class FakeDayTurn extends DayTurnNotifier {
  @override
  bool build() => true;

  /// The day turned.
  void end() => state = false;
}

/// Ends the turn of the [FakeDayTurn] of [container].
void endDayTurn(ProviderContainer container) {
  (container.read(dayTurnProvider.notifier) as FakeDayTurn).end();
}
