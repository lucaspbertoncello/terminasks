import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/sound/sound_actions_provider.dart';

import '../../support/drag/card_in_hand.dart';
import '../../support/platform/on_windows.dart';
import '../../support/pump/pump_categories_panel.dart';
import '../../support/sound/moment_acts.dart';
import '../../support/sound/recorded_sounds.dart';
import '../../support/sound/sound_moments.dart';
import '../../support/sound/steps/category_steps.dart';
import '../../support/sound/steps/day_turn_steps.dart';
import '../../support/sound/steps/form_steps.dart';
import '../../support/sound/test_moments.dart';

final MomentAct _escape = pressKey(LogicalKeyboardKey.escape);

/// Something that is heard in each group but [_dayTurn], in an order in which
/// each one begins where the one before it ended.
final Map<String, MomentStep> _oneOfEach = {
  // What `silent` does.
  'sound': MomentStep(inOrder([press('j'), press('x')])),
  'board': MomentStep(press('c')),
  'drag': const MomentStep(_takeAndDrop),
  'filters': MomentStep(press('f')),
  // It goes by the `onSound` of the form.
  'form': MomentStep(
    pressKey(LogicalKeyboardKey.arrowDown),
    before: inOrder([_escape, openFormOf('budget'), clearHour('startField')]),
  ),
  'notes': MomentStep(press('b'), before: inOrder([_escape, _escape])),
  'command': MomentStep(press(':'), before: _escape),
  'heatmap': MomentStep(press('v'), before: inOrder([_escape, press('v')])),
  'agenda': MomentStep(press('+'), before: press('V')),
  'panels': MomentStep(
    click(rowPart('est', 'color:2')),
    before: openCategories,
  ),
};

const String _dayTurn = 'dayTurn';

Future<void> _takeAndDrop(WidgetTester tester) async {
  final hand = await CardInHand.take(tester, 'budget');
  await hand.drop();
}

Future<void> _turnSound(WidgetTester tester, {required bool isOn}) {
  return tester.container().read(soundActionsProvider).turn(isOn: isOn);
}

void main() {
  test('there is something of every group that was measured', () {
    expect([..._oneOfEach.keys, _dayTurn], unorderedEquals(soundGroups()));
  });

  // The same things are done with the sound on: otherwise the silence could be
  // of something that was not done.
  for (final isOn in [true, false]) {
    final heard = isOn ? isNotEmpty : isEmpty;
    final name = isOn ? 'on, all is heard' : 'off, nothing is';

    testWidgets('with the sound $name, whatever the group', (tester) async {
      final sounds = RecordedSounds();
      await openToday(tester, sounds);
      await _turnSound(tester, isOn: isOn);

      for (final MapEntry(key: group, value: step) in _oneOfEach.entries) {
        expect(await soundsOf(step, tester, sounds), heard, reason: group);
      }
    }, variant: onWindows);

    testWidgets('with the sound $name as the day turns', (tester) async {
      final sounds = RecordedSounds();
      final turn = dayTurnSteps['turn']!;
      await turn.open(tester, sounds);
      await _turnSound(tester, isOn: isOn);

      expect(await soundsOf(turn, tester, sounds), heard);
    }, variant: onWindows);
  }
}
