import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/domain/views/app_view.dart';

import '../drag/block_in_hand.dart';
import '../drag/size_in_hand.dart';
import '../input/press_character.dart';
import '../input/turn_wheel.dart';
import '../look/agenda_state.dart';
import 'pump_agenda_day.dart';
import 'pump_agenda_state.dart';
import 'pump_day.dart';

/// Longer than any movement of the agenda: a lit fuse never stops, so nothing
/// waits for the screen to be still.
const Duration _stillness = Duration(seconds: 1);

/// The keys that take the app from the board, on today, to each state that is
/// not only the agenda of this week.
const Map<String, List<String>> _keys = {
  'agendaNextWeek': ['v', '}'],
  'agendaPastWeek': ['v', '{'],
  'agendaSelected': ['v', 'j', 'l', 'l', 'l', 'j', 'j', 'j', 'j'],
};

/// Opens the app on the board, with what was saved in the state [name] of
/// `agenda_look.json`, and takes it there as the person does: by the keys, the
/// wheel and the mouse. What the mouse took is still in its hand when the test
/// ends.
Future<AgendaState> walkToAgendaState(
  WidgetTester tester,
  String name, {
  Tone tone = Tone.dark,
  double pixelRatio = 1,
}) async {
  final state = agendaState(name);
  await pumpAgendaScene(
    tester,
    state,
    tone: tone,
    view: AppView.board,
    pixelRatio: pixelRatio,
  );
  for (final key in _keys[name] ?? const ['v']) {
    await pressCharacter(tester, key);
    await waitForDatabase(tester);
    await tester.pump(_stillness);
  }
  switch (name) {
    case 'agendaCrowded':
      // It opens far from what is planned before dawn.
      final sight = agendaSight(tester).center;
      await turnWheel(tester, sight, const Offset(0, -2000));
    case 'agendaMoving':
      final hand = await BlockInHand.take(tester, 'dinner');
      await hand.bringBy(const Offset(393.64, -88));
    case 'agendaStretching':
      final hand = await BlockInHand.stretch(tester, 'budget');
      await hand.bringBy(const Offset(0, 45));
    case 'agendaSizingDays':
      final border = borderBefore(tester, Day(2026, 12, 25));
      final hand = await SizeInHand.press(tester, border);
      await hand.bringBy(const Offset(60, 0));
  }
  // What was under the mouse before the border got there dims again.
  await tester.pump();
  await tester.pump(_stillness);
  return state;
}
