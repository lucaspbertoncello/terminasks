import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/domain/calendar/day.dart';

/// A jump of the tab of [day]. The [count] tells it from another jump of the
/// same day.
typedef DayPulse = ({int count, Day day});

/// The last jump of a tab of the week, or null when none has jumped.
final NotifierProvider<DayPulseNotifier, DayPulse?> dayPulseProvider =
    NotifierProvider(DayPulseNotifier.new);

/// Makes the tabs of the week jump, to show where a task went.
class DayPulseNotifier extends Notifier<DayPulse?> {
  @override
  DayPulse? build() => null;

  /// Makes the tab of [day] jump.
  void pulse(Day day) => state = (count: (state?.count ?? 0) + 1, day: day);
}
