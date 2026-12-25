import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/ui/board/day/initial_today_provider.dart';

/// The day it is, as the screen knows it: it changes when the day is turned,
/// and not by the clock alone.
final NotifierProvider<TodayNotifier, Day> todayProvider = NotifierProvider(
  TodayNotifier.new,
);

/// Turns the day.
class TodayNotifier extends Notifier<Day> {
  @override
  Day build() => ref.watch(initialTodayProvider);

  /// Makes [day] the day it is.
  void turnTo(Day day) => state = day;
}
