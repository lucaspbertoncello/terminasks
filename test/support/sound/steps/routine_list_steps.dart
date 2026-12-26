import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../pump/pump_command_app.dart';
import '../../pump/pump_routine_list.dart';
import '../moment_acts.dart';
import '../recorded_sounds.dart';
import '../test_moments.dart';

/// The moments of the group `panels` that are of the fixed tasks, each one in
/// an app of its own.
final MomentSteps routineListSteps = {
  'fixedClose': _inList(pressKey(LogicalKeyboardKey.escape)),
  'fixedAsk': _inList(click(routinePart('gym', 'stop'))),
  'fixedKeep': _inList(
    click(routinePart('gym', 'keep')),
    before: [click(routinePart('gym', 'stop'))],
  ),
  'fixedStopInList': _inList(
    click(routinePart('gym', 'confirm')),
    before: [click(routinePart('gym', 'stop'))],
  ),
  'fixedEdit': _inList(click(routinePart('gym', 'edit'))),
  'fixedEditSave': _inList(
    pressKey(LogicalKeyboardKey.enter),
    before: [click(routinePart('gym', 'edit'))],
  ),
  'fixedNew': _inList(click(listPart('new'))),
};

/// The moment of [act], with the list of the routines open, after [before].
MomentStep _inList(MomentAct act, {List<MomentAct> before = const []}) {
  return MomentStep(
    act,
    before: inOrder([openRoutineList, ...before]),
    open: _openScene,
  );
}

Future<void> _openScene(WidgetTester tester, RecordedSounds sounds) {
  return pumpCommandApp(tester, playSound: sounds.play);
}
