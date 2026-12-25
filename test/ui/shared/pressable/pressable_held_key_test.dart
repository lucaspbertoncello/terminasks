import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/input/press_tab.dart';
import '../../../support/pump/pump_pressables.dart';

void main() {
  for (final key in [
    LogicalKeyboardKey.enter,
    LogicalKeyboardKey.numpadEnter,
    LogicalKeyboardKey.space,
  ]) {
    testWidgets('holding ${key.debugName} presses once', (tester) async {
      var presses = 0;
      await pumpPressables(tester, [testPressable(onPressed: () => presses++)]);
      await pressTab(tester);

      await tester.sendKeyDownEvent(key);
      for (var i = 0; i < 2; i++) {
        expect(await tester.sendKeyRepeatEvent(key), isTrue);
      }
      expect(presses, 1);

      await tester.sendKeyUpEvent(key);
      await tester.sendKeyEvent(key);
      expect(presses, 2);
    });
  }

  testWidgets('holding Tab goes on from one to the next', (tester) async {
    final pressed = <String>[];
    await pumpPressables(tester, [
      for (final name in ['first', 'second', 'third'])
        testPressable(onPressed: () => pressed.add(name)),
    ]);

    await tester.sendKeyDownEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    for (var i = 0; i < 2; i++) {
      await tester.sendKeyRepeatEvent(LogicalKeyboardKey.tab);
      await tester.pump();
    }
    await tester.sendKeyUpEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);

    expect(pressed, ['third']);
  });
}
