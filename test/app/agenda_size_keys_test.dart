import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/agenda/agenda_size.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/ui/agenda/agenda_size_provider.dart';
import 'package:terminasks/ui/sound/app_sound.dart';
import 'package:terminasks/ui/status_bar/status_message_provider.dart';

import '../support/clock/running_clock.dart';
import '../support/drag/size_in_hand.dart';
import '../support/drag/size_of_agenda.dart';
import '../support/input/press_character.dart';
import '../support/platform/on_windows.dart';
import '../support/pump/pump_agenda_day.dart';
import '../support/pump/pump_day.dart';
import '../support/sound/recorded_sounds.dart';

const Size _smallest = Size(980, 640);

void main() {
  testWidgets(
    '+ and = make the hours taller, - and _ shorter, and 0 takes them '
    'to the standard size, which it says, and each one is heard',
    (tester) async {
      final sounds = RecordedSounds();
      await pumpAgendaDay(tester, playSound: sounds.play);
      expect(mayRestore(tester), isFalse);

      for (final (character, height) in [
        ('+', 50),
        ('=', 56),
        ('-', 50),
        ('_', 44),
        ('_', 38),
      ]) {
        expect(await pressCharacter(tester, character), isTrue);
        await tester.pump();
        expect(agendaSizeOf(tester).hourHeight, height, reason: character);
        expect(
          tester.getCenter(agendaHour(15)).dy -
              tester.getCenter(agendaHour(14)).dy,
          height,
        );
      }
      expect(mayRestore(tester), isTrue);

      expect(await pressCharacter(tester, '0'), isTrue);
      await tester.pump();
      expect(agendaSizeOf(tester), AgendaSize.standard);
      expect(mayRestore(tester), isFalse);
      expect(find.text('agenda: tamanho padrão'), findsOneWidget);
      expect(sounds.asked, List.filled(6, AppSound.tick));
      await tester.pump(const Duration(seconds: 2));
    },
    variant: onWindows,
  );

  testWidgets('a key that is held goes on until the most and the least', (
    tester,
  ) async {
    await pumpAgendaDay(tester);

    for (final (character, heights) in [
      ('+', [50, 56, 62, 68, 74, 80, 86, 92, 96, 96]),
      ('-', [90, 84, 78, 72, 66, 60, 54, 48, 42, 36, 32, 32]),
    ]) {
      final key = keyOf(character);
      await tester.sendKeyDownEvent(key, character: character);
      expect(agendaSizeOf(tester).hourHeight, heights.first);
      for (final height in heights.skip(1)) {
        await tester.sendKeyRepeatEvent(key, character: character);
        await tester.pump();
        expect(agendaSizeOf(tester).hourHeight, height);
      }
      await tester.sendKeyUpEvent(key);
    }
  }, variant: onWindows);

  testWidgets('with the board on screen the keys are for nobody', (
    tester,
  ) async {
    final tall = AgendaSize.standard.withHourHeight(60);
    final container = await pumpDay(tester);
    container.read(agendaSizeProvider.notifier).setHourHeight(60);

    for (final character in ['+', '=', '-', '_', '0']) {
      expect(await pressCharacter(tester, character), isFalse);
    }

    expect(container.read(agendaSizeProvider), tall);
    expect(container.read(statusMessageProvider), isNull);
  }, variant: onWindows);

  for (final (name, change) in [
    ('a key', (WidgetTester tester) => pressCharacter(tester, '-')),
    (
      'a drag of the days',
      (WidgetTester tester) async {
        final border = borderBefore(tester, Day(2026, 12, 25));
        final hand = await SizeInHand.press(tester, border);
        await hand.bringBy(const Offset(-30, 0));
        await hand.drop();
      },
    ),
  ]) {
    testWidgets('after $name changes the size, the agenda does not go back to '
        'where it opens', (tester) async {
      await pumpAgendaDay(
        tester,
        physicalSize: _smallest,
        readNow: runningClock(tester),
      );
      await change(tester);
      await tester.pump();
      expect(agendaSizeOf(tester), isNot(AgendaSize.standard));
      final place = agendaScroll(tester).pixels;
      expect(place, greaterThan(0));

      await tester.pump(const Duration(minutes: 15));

      expect(agendaScroll(tester).pixels, place);
    }, variant: onWindows);
  }
}
