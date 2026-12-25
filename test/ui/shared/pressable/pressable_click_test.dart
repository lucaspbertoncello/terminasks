import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/pump/pump_pressables.dart';

void main() {
  for (final (name, path, presses) in const [
    ('moves inside it', [Offset(40, 0)], 1),
    ('is released just outside it', [Offset(-5, 0)], 0),
    ('is released far from it', [Offset(40, 0), Offset(40, 200)], 0),
    ('leaves it and comes back', [Offset(40, 200), Offset(40, 0)], 1),
  ]) {
    testWidgets('a mouse that $name presses $presses times', (tester) async {
      var count = 0;
      await pumpPressables(tester, [testPressable(onPressed: () => count++)]);

      final mouse = await _pressLeftEnd(tester);
      final start = _leftEnd(tester);
      for (final step in path) {
        await mouse.moveTo(start + step);
      }
      await mouse.up();

      expect(count, presses);
    });
  }

  testWidgets('the right button of the mouse presses nothing', (tester) async {
    var presses = 0;
    await pumpPressables(tester, [testPressable(onPressed: () => presses++)]);

    final mouse = await _pressLeftEnd(tester, buttons: kSecondaryButton);
    await mouse.up();

    expect(presses, 0);
  });

  testWidgets('one disabled while the mouse is down is not pressed', (
    tester,
  ) async {
    var presses = 0;
    await pumpPressables(tester, [testPressable(onPressed: () => presses++)]);

    final mouse = await _pressLeftEnd(tester);
    await pumpPressables(tester, [testPressable(onPressed: null)]);
    await mouse.up();

    expect(presses, 0);
    await tester.tap(firstPressable, kind: PointerDeviceKind.mouse);
    expect(presses, 0);
  });

  testWidgets('one that moved away from under the mouse is not pressed', (
    tester,
  ) async {
    var presses = 0;
    final pressable = testPressable(onPressed: () => presses++);
    await pumpPressables(tester, [pressable]);

    final mouse = await _pressLeftEnd(tester);
    await pumpPressables(tester, [pressable, const SizedBox(height: 200)]);
    await mouse.up();

    expect(presses, 0);
  });
}

/// A point inside the first pressable, against its left side.
Offset _leftEnd(WidgetTester tester) {
  return tester.getRect(firstPressable).centerLeft + const Offset(1, 0);
}

/// Holds the mouse down at the left end of the first pressable.
Future<TestGesture> _pressLeftEnd(
  WidgetTester tester, {
  int buttons = kPrimaryButton,
}) {
  return tester.startGesture(
    _leftEnd(tester),
    kind: PointerDeviceKind.mouse,
    buttons: buttons,
  );
}
