import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/input/press_tab.dart';
import '../../../support/pump/pump_pressables.dart';

/// Something painted outside the pressables, as the ground of the app is.
const Widget _ground = ColoredBox(
  color: Color(0xFF000000),
  child: SizedBox(width: 120, height: 40),
);

void main() {
  testWidgets('a mouse click outside takes the focus and the ring away', (
    tester,
  ) async {
    var presses = 0;
    await pumpPressables(tester, [
      testPressable(onPressed: () => presses++),
      _ground,
    ]);
    await pressTab(tester);

    await tester.tap(find.byWidget(_ground), kind: PointerDeviceKind.mouse);
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pump();

    expect(presses, 0);
    expect(firstPressable, isNot(paints..drrect()));
  });

  testWidgets('a mouse click on it keeps the focus it had', (tester) async {
    var presses = 0;
    await pumpPressables(tester, [testPressable(onPressed: () => presses++)]);
    await pressTab(tester);

    await tester.tap(firstPressable, kind: PointerDeviceKind.mouse);
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);

    expect(presses, 2);
  });

  testWidgets('a mouse click outside leaves the focus of another alone', (
    tester,
  ) async {
    final focus = FocusNode();
    addTearDown(focus.dispose);
    await pumpPressables(tester, [
      testPressable(),
      Focus(focusNode: focus, child: _ground),
    ]);
    focus.requestFocus();
    await tester.pump();

    await tester.tap(find.byWidget(_ground), kind: PointerDeviceKind.mouse);
    await tester.pump();

    expect(focus.hasFocus, isTrue);
  });
}
