import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/ui/board/day/initial_today_provider.dart';
import 'package:terminasks/ui/sound/app_sound.dart';
import 'package:terminasks/ui/sound/play_sound_provider.dart';

/// The day whose tasks are on screen.
final NotifierProvider<OpenDayNotifier, Day> openDayProvider = NotifierProvider(
  OpenDayNotifier.new,
);

/// Opens the days.
class OpenDayNotifier extends Notifier<Day> {
  // Not `todayProvider`: the day on screen stays when today turns.
  @override
  Day build() => ref.watch(initialTodayProvider);

  /// Opens [day]. It does nothing when it is already open.
  void open(Day day) {
    if (day == state) {
      return;
    }
    state = day;
    ref.read(playSoundProvider)(AppSound.navigate);
  }

  /// Opens [day] in silence, because the day turned to it: nobody went there.
  void turnTo(Day day) => state = day;
}
