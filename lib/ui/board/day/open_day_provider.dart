import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/ui/board/day/initial_today_provider.dart';

/// The day whose tasks are on screen.
final NotifierProvider<OpenDayNotifier, Day> openDayProvider = NotifierProvider(
  OpenDayNotifier.new,
);

/// Opens the days.
class OpenDayNotifier extends Notifier<Day> {
  // Not `todayProvider`: the day on screen stays when today turns.
  @override
  Day build() => ref.watch(initialTodayProvider);

  /// Opens [day].
  void open(Day day) => state = day;
}
