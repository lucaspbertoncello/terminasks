import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/input/press_tab.dart';
import '../../../support/input/press_with_control.dart';
import '../../../support/pump/pump_pressables.dart';

void main() {
  testWidgets('a link is read as a link, and not as a button', (tester) async {
    await pumpPressables(tester, [testPressable(isLink: true)]);

    expect(
      tester.getSemantics(firstPressable),
      isSemantics(
        label: 'modo',
        isLink: true,
        isButton: false,
        isFocusable: true,
        hasTapAction: true,
      ),
    );
  });

  testWidgets('of the keys, only Enter presses a link, once while it is held', (
    tester,
  ) async {
    var presses = 0;
    await pumpPressables(tester, [
      testPressable(isLink: true, onPressed: () => presses++),
    ]);
    await pressTab(tester);

    await tester.sendKeyEvent(LogicalKeyboardKey.space);
    expect(presses, 0);

    await tester.sendKeyDownEvent(LogicalKeyboardKey.enter);
    await tester.sendKeyRepeatEvent(LogicalKeyboardKey.enter);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.enter);
    expect(presses, 1);

    await tester.sendKeyEvent(LogicalKeyboardKey.numpadEnter);
    expect(presses, 2);
  });

  testWidgets('Ctrl+Enter does not press a link', (tester) async {
    var presses = 0;
    await pumpPressables(tester, [
      testPressable(isLink: true, onPressed: () => presses++),
    ]);
    await pressTab(tester);

    await pressWithControl(tester, LogicalKeyboardKey.enter);

    expect(presses, 0);
  });

  testWidgets('Space on a link, pressed or held, goes on to who is around', (
    tester,
  ) async {
    final heard = <Type>[];
    await pumpPressables(tester, [
      Focus(
        canRequestFocus: false,
        onKeyEvent: (_, event) {
          heard.add(event.runtimeType);
          return KeyEventResult.handled;
        },
        child: testPressable(isLink: true),
      ),
    ]);
    await pressTab(tester);
    heard.clear();

    await tester.sendKeyDownEvent(LogicalKeyboardKey.space);
    await tester.sendKeyRepeatEvent(LogicalKeyboardKey.space);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.space);

    expect(heard, [KeyDownEvent, KeyRepeatEvent, KeyUpEvent]);
  });

  testWidgets('a release only counts where the control says it is inside', (
    tester,
  ) async {
    var presses = 0;
    await pumpPressables(tester, [
      testPressable(
        onPressed: () => presses++,
        isInside: (local) => local.dx < 50,
      ),
    ]);
    final corner = tester.getTopLeft(firstPressable);

    for (final (x, count) in [(60.0, 0), (40.0, 1)]) {
      final mouse = await tester.startGesture(
        corner + const Offset(10, 10),
        kind: PointerDeviceKind.mouse,
      );
      await mouse.moveTo(corner + Offset(x, 10));
      await mouse.up();
      expect(presses, count);
    }
  });
}
