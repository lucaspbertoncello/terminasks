import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/input/add_mouse.dart';
import '../../../support/pump/pump_pressables.dart';

void main() {
  testWidgets('a click presses at once, also where nothing is drawn', (
    tester,
  ) async {
    var presses = 0;
    await pumpPressables(tester, [testPressable(onPressed: () => presses++)]);

    final corner = tester.getTopLeft(firstPressable) + const Offset(1, 1);
    await tester.tapAt(corner, kind: PointerDeviceKind.mouse);
    await tester.pump();

    expect(presses, 1);
  });

  testWidgets('the cursor is the click one, the plain one when disabled', (
    tester,
  ) async {
    final mouse = await addMouse(tester);
    final tracker = RendererBinding.instance.mouseTracker;

    await pumpPressables(tester, [testPressable()]);
    await mouse.moveTo(tester.getCenter(firstPressable));
    expect(tracker.debugDeviceActiveCursor(1), SystemMouseCursors.click);

    await pumpPressables(tester, [testPressable(onPressed: null)]);
    expect(tracker.debugDeviceActiveCursor(1), SystemMouseCursors.basic);
  });

  testWidgets('the builder hears the mouse come and go, even after a touch', (
    tester,
  ) async {
    final seen = <Set<WidgetState>>[];
    await pumpPressables(tester, [testPressable(seen: seen)]);
    // A finger makes Flutter hold its own highlights back: the mouse counts
    // all the same.
    await tester.tap(firstPressable);
    final mouse = await addMouse(tester);

    await mouse.moveTo(tester.getTopLeft(firstPressable) + const Offset(1, 1));
    await tester.pump();
    expect(seen.last, {WidgetState.hovered});

    await mouse.moveTo(Offset.zero);
    await tester.pump();
    expect(seen.last, isEmpty);
  });

  testWidgets('a disabled one is never hovered and says it is disabled', (
    tester,
  ) async {
    final seen = <Set<WidgetState>>[];
    await pumpPressables(tester, [testPressable(onPressed: null, seen: seen)]);
    final mouse = await addMouse(tester);

    await mouse.moveTo(tester.getCenter(firstPressable));
    await tester.pump();

    expect(seen.last, {WidgetState.disabled});
    expect(
      tester.getSemantics(firstPressable),
      isSemantics(
        label: 'modo',
        isButton: true,
        hasEnabledState: true,
        isEnabled: false,
        isFocusable: false,
        hasTapAction: false,
      ),
    );
  });

  testWidgets('only the label is read, as a button that can be pressed', (
    tester,
  ) async {
    var presses = 0;
    await pumpPressables(tester, [testPressable(onPressed: () => presses++)]);

    expect(
      tester.getSemantics(firstPressable),
      isSemantics(
        label: 'modo',
        isButton: true,
        hasToggledState: false,
        hasEnabledState: true,
        isEnabled: true,
        isFocusable: true,
        hasTapAction: true,
      ),
    );
    expect(find.semantics.byLabel(RegExp('escuro')), findsNothing);

    tester.semantics.tap(find.semantics.byLabel('modo'));
    expect(presses, 1);
  });

  testWidgets('it stays apart from the named group around it', (tester) async {
    await pumpPressables(tester, [
      Semantics(container: true, label: 'rodapé', child: testPressable()),
    ]);

    expect(tester.getSemantics(firstPressable), isSemantics(label: 'modo'));
  });

  testWidgets('a toggle says its state and not that it is a button', (
    tester,
  ) async {
    for (final isToggled in [true, false]) {
      await pumpPressables(tester, [testPressable(isToggled: isToggled)]);

      expect(
        tester.getSemantics(firstPressable),
        isSemantics(
          label: 'modo',
          isButton: false,
          hasToggledState: true,
          isToggled: isToggled,
          hasTapAction: true,
        ),
      );
    }
  });
}
