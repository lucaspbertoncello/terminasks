import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/input/press_tab.dart';
import '../../../support/pump/pump_pressables.dart';

// What a control needs to open a list, or to be a line of one.
void main() {
  testWidgets('takes the focus through the node of who uses it, and leaves '
      'the node alone when it goes', (tester) async {
    var presses = 0;
    final focus = FocusNode();
    await pumpPressables(tester, [
      testPressable(focusNode: focus, onPressed: () => presses++),
    ]);

    focus.requestFocus();
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    expect(presses, 1);

    await tester.pumpWidget(const SizedBox());
    // A node that was already let go throws here.
    focus.dispose();
  });

  testWidgets('says whether what it opens is open', (tester) async {
    for (final isExpanded in [true, false]) {
      await pumpPressables(tester, [testPressable(isExpanded: isExpanded)]);

      expect(
        tester.getSemantics(firstPressable),
        isSemantics(
          label: 'modo',
          isButton: true,
          hasExpandedState: true,
          isExpanded: isExpanded,
        ),
      );
    }
  });

  testWidgets('one that opens nothing does not say it is closed', (
    tester,
  ) async {
    await pumpPressables(tester, [testPressable()]);

    expect(
      tester.getSemantics(firstPressable),
      isSemantics(label: 'modo', hasExpandedState: false),
    );
  });

  for (final hasFocusRing in [true, false]) {
    testWidgets('the builder hears of the focus that a key brings, '
        '${hasFocusRing ? 'with' : 'without'} the ring', (tester) async {
      final seen = <Set<WidgetState>>[];
      await pumpPressables(tester, [
        testPressable(hasFocusRing: hasFocusRing, seen: seen),
      ]);
      expect(seen.last, isEmpty);

      await pressTab(tester);
      expect(seen.last, {WidgetState.focused});
      expect(
        firstPressable,
        hasFocusRing ? (paints..drrect()) : isNot(paints..drrect()),
      );

      await tester.tap(firstPressable, kind: PointerDeviceKind.mouse);
      await tester.pump();
      expect(seen.last, {WidgetState.hovered});
    });
  }

  testWidgets('one that is disabled is not focused anymore', (tester) async {
    final seen = <Set<WidgetState>>[];
    await pumpPressables(tester, [testPressable(seen: seen)]);
    await pressTab(tester);

    await pumpPressables(tester, [testPressable(onPressed: null, seen: seen)]);

    expect(seen.last, {WidgetState.disabled});
  });
}
