import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/ui/board/day/day_turning_provider.dart';

/// A day that is turning on the screen until the test ends it, whatever the
/// clock says.
final class FakeDayTurn extends DayTurningNotifier {
  @override
  bool build() => true;
}

/// Ends the turn of the [FakeDayTurn] of [container].
void endDayTurn(ProviderContainer container) {
  container.read(dayTurningProvider.notifier).end();
}
