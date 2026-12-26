import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../input/click_on.dart';
import '../input/focus_task.dart';
import '../input/press_character.dart';
import '../input/press_with_shift.dart';
import '../pump/pump_layers.dart';
import 'test_moments.dart';

/// Presses the key that writes [character].
MomentAct press(String character) {
  return (tester) => pressCharacter(tester, character);
}

/// Presses [key].
MomentAct pressKey(LogicalKeyboardKey key) {
  return (tester) => tester.sendKeyEvent(key);
}

/// Presses [key] with Shift held down.
MomentAct pressShifted(LogicalKeyboardKey key) {
  return (tester) => pressWithShift(tester, key);
}

/// Clicks with the mouse on [part].
MomentAct click(Finder part) =>
    (tester) => clickOn(tester, part);

/// Selects the task [id] by its focus.
MomentAct goToTask(String id) =>
    (tester) => focusTask(tester, id);

/// Does [acts] one after the other, and waits for each one.
MomentAct inOrder(List<MomentAct> acts) {
  return (tester) async {
    for (final act in acts) {
      await act(tester);
      await settleLayer(tester);
    }
  };
}
