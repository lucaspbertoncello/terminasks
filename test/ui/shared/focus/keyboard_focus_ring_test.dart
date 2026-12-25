import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/input/press_tab.dart';
import '../../../support/pump/pump_pressables.dart';

/// Where nothing is.
const Offset _corner = Offset(1, 1);

void main() {
  late FocusNode focus;
  setUp(() => focus = FocusNode());
  tearDown(() => focus.dispose());

  testWidgets('the focus that the code gives has no ring after a click', (
    tester,
  ) async {
    await pumpPressables(tester, [testPressable(focusNode: focus)]);
    await tester.tapAt(_corner, kind: PointerDeviceKind.mouse);

    focus.requestFocus();
    await tester.pump();

    expect(focus.hasFocus, isTrue);
    expect(firstPressable, isNot(paints..drrect()));
  });

  testWidgets('the focus that the code gives has a ring after a key, also one '
      'that came after a click', (tester) async {
    await pumpPressables(tester, [testPressable(focusNode: focus)]);
    await tester.tapAt(_corner, kind: PointerDeviceKind.mouse);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);

    focus.requestFocus();
    await tester.pump();

    expect(firstPressable, paints..drrect());
  });

  testWidgets('Tab brings the ring after a click', (tester) async {
    await pumpPressables(tester, [testPressable(focusNode: focus)]);
    await tester.tapAt(_corner, kind: PointerDeviceKind.mouse);

    await pressTab(tester);

    expect(firstPressable, paints..drrect());
  });

  for (final kind in [PointerDeviceKind.mouse, PointerDeviceKind.touch]) {
    testWidgets('a press on the control hides the ring and keeps the focus: '
        '${kind.name}', (tester) async {
      await pumpPressables(tester, [testPressable(focusNode: focus)]);
      await pressTab(tester);
      expect(firstPressable, paints..drrect());

      await tester.tap(firstPressable, kind: kind);
      await tester.pump();

      expect(focus.hasFocus, isTrue);
      expect(firstPressable, isNot(paints..drrect()));
    });
  }

  testWidgets('a mouse that only moves does not hide the ring', (tester) async {
    await pumpPressables(tester, [testPressable()]);
    await pressTab(tester);

    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: Offset.zero);
    addTearDown(mouse.removePointer);
    await mouse.moveTo(tester.getCenter(firstPressable));
    await tester.pump();

    expect(firstPressable, paints..drrect());
  });

  testWidgets('a key that comes up after a click brings no ring', (
    tester,
  ) async {
    await pumpPressables(tester, [testPressable(focusNode: focus)]);
    await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
    await tester.tapAt(_corner, kind: PointerDeviceKind.mouse);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);

    focus.requestFocus();
    await tester.pump();

    expect(firstPressable, isNot(paints..drrect()));
  });

  testWidgets('it takes no key from the app', (tester) async {
    await pumpPressables(tester, [testPressable(focusNode: focus)]);

    expect(await tester.sendKeyEvent(LogicalKeyboardKey.keyB), isFalse);
  });

  testWidgets('off the screen it hears nothing and changes nothing', (
    tester,
  ) async {
    await pumpPressables(tester, [testPressable()]);
    await pressTab(tester);

    await tester.pumpWidget(const SizedBox());

    final manager = FocusManager.instance;
    expect(manager.highlightStrategy, FocusHighlightStrategy.alwaysTraditional);
    manager.highlightStrategy = FocusHighlightStrategy.automatic;
    await tester.sendKeyEvent(LogicalKeyboardKey.keyB);
    await tester.tapAt(_corner, kind: PointerDeviceKind.mouse);
    expect(manager.highlightStrategy, FocusHighlightStrategy.automatic);
  });
}
