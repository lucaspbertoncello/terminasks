import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/tasks/task.dart';

import '../support/drag/size_in_hand.dart';
import '../support/drag/size_of_agenda.dart';
import '../support/input/press_character.dart';
import '../support/input/turn_wheel.dart';
import '../support/platform/on_windows.dart';
import '../support/pump/agenda_middle.dart';
import '../support/pump/pump_agenda_day.dart';
import '../support/tasks/agenda_tasks.dart';

const double _quarterPast3 = 15.25;

/// Shows the agenda with 15:15 in the middle of what scrolls, which so is on a
/// whole pixel.
Future<void> _pumpAtQuarterPast3(
  WidgetTester tester, {
  List<Task> tasks = const [],
}) async {
  await pumpAgendaDay(tester, tasks: tasks, physicalSize: const Size(980, 641));
  await bringToMiddle(tester, _quarterPast3);
}

Future<void> _press(WidgetTester tester, String character) async {
  await pressCharacter(tester, character);
  await tester.pump();
}

void _expectInTheMiddle(WidgetTester tester, double hours) {
  expect(
    heightOfHour(tester, hours),
    closeTo(agendaMiddle(tester), 1),
    reason: 'with hours of ${agendaSizeOf(tester).hourHeight} px',
  );
}

void main() {
  for (final (name, tasks) in [
    ('alone', const <Task>[]),
    ('below the two strips', twoStrips()),
  ]) {
    testWidgets('five times + leaves 15:15 in the middle, with the hours '
        '$name, and five times - takes everything back', (tester) async {
      await _pumpAtQuarterPast3(tester, tasks: tasks);
      final place = agendaScroll(tester).pixels;

      for (final height in [50, 56, 62, 68, 74]) {
        await _press(tester, '+');
        expect(agendaSizeOf(tester).hourHeight, height);
        _expectInTheMiddle(tester, _quarterPast3);
      }
      for (var times = 0; times < 5; times++) {
        await _press(tester, '-');
      }

      expect(agendaSizeOf(tester).hourHeight, 44);
      expect(agendaScroll(tester).pixels, place);
    }, variant: onWindows);
  }

  testWidgets('the hours dragged from 44 to 96 px, one by one, leave 15:15 in '
      'the middle', (tester) async {
    await _pumpAtQuarterPast3(tester);
    final hand = await SizeInHand.press(tester, onTheHours(tester));

    for (var height = 46; height <= 96; height++) {
      await hand.bringBy(Offset(0, (height - 44) * 3));
      expect(agendaSizeOf(tester).hourHeight, height);
      _expectInTheMiddle(tester, _quarterPast3);
    }

    await hand.drop();
    _expectInTheMiddle(tester, _quarterPast3);
  }, variant: onWindows);

  testWidgets('an hour that the end took from the middle comes back to it, '
      'until the person scrolls', (tester) async {
    await _pumpAtQuarterPast3(tester);
    final sight = agendaSight(tester);
    final toTheEnd = Offset(0, agendaScroll(tester).maxScrollExtent);
    await turnWheel(tester, sight.center, toTheEnd);
    final place = agendaScroll(tester).pixels;

    await _press(tester, '-');
    expect(agendaScroll(tester).pixels, agendaScroll(tester).maxScrollExtent);
    await _press(tester, '+');
    expect(agendaScroll(tester).pixels, place);

    await _press(tester, '-');
    await turnWheel(tester, sight.center, const Offset(0, -30));
    final inTheMiddle =
        14 + (agendaMiddle(tester) - heightOfHour(tester, 14)) / 38;
    await _press(tester, '+');
    _expectInTheMiddle(tester, inTheMiddle);
  }, variant: onWindows);
}
