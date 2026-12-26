import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/agenda/agenda_size.dart';
import 'package:terminasks/ui/agenda/agenda_size_provider.dart';
import 'package:terminasks/ui/agenda/initial_agenda_size_provider.dart';
import 'package:terminasks/ui/sound/app_sound.dart';
import 'package:terminasks/ui/sound/sound_player_provider.dart';

import '../support/clock/running_clock.dart';
import '../support/input/click_on.dart';
import '../support/input/turn_wheel.dart';
import '../support/platform/on_windows.dart';
import '../support/pump/agenda_middle.dart';
import '../support/pump/pump_agenda_day.dart';
import '../support/sound/play_nothing.dart';
import '../support/sound/recorded_sounds.dart';
import '../support/tasks/agenda_tasks.dart';

/// Shows the agenda in the smallest window, with hours of 60 px.
Future<void> _pumpTall(
  WidgetTester tester, {
  SoundPlayer playSound = playNothing,
}) {
  return pumpAgendaDay(
    tester,
    tasks: [timedTask('noon', start: 12, end: 13)],
    physicalSize: const Size(980, 640),
    readNow: runningClock(tester),
    playSound: playSound,
    overrides: [
      initialAgendaSizeProvider.overrideWithValue(
        AgendaSize.standard.withHourHeight(60),
      ),
    ],
  );
}

Future<void> _restore(WidgetTester tester) async {
  await clickOn(tester, find.byKey(const ValueKey('restore')));
  await tester.pump();
  expect(tester.container().read(agendaSizeProvider), AgendaSize.standard);
}

void main() {
  testWidgets('restaurar is heard', (tester) async {
    final sounds = RecordedSounds();
    await _pumpTall(tester, playSound: sounds.play);

    await _restore(tester);

    expect(sounds.asked, [AppSound.tick]);
  }, variant: onWindows);

  testWidgets('the standard size leaves in the middle the hour that was there, '
      'also a while later', (tester) async {
    await _pumpTall(tester);
    final hour = 14 + (agendaMiddle(tester) - heightOfHour(tester, 14)) / 60;

    await _restore(tester);
    expect(heightOfHour(tester, hour), closeTo(agendaMiddle(tester), 1));
    final place = agendaScroll(tester).pixels;

    await tester.pump(const Duration(minutes: 15));
    expect(agendaScroll(tester).pixels, place);
  }, variant: onWindows);

  testWidgets('from the end of the hours, it goes to the new end at once', (
    tester,
  ) async {
    await _pumpTall(tester);
    final scroll = agendaScroll(tester);
    final end = scroll.maxScrollExtent;
    await turnWheel(tester, agendaSight(tester).center, Offset(0, end));
    expect(scroll.pixels, end);

    await _restore(tester);

    expect(scroll.maxScrollExtent, lessThan(end));
    for (var frame = 0; frame < 30; frame++) {
      expect(scroll.pixels, scroll.maxScrollExtent);
      await tester.pump(const Duration(milliseconds: 16));
    }
  }, variant: onWindows);
}
