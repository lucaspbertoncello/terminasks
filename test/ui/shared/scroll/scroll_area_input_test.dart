import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/input/scroll_with_two_fingers.dart';
import '../../../support/input/turn_wheel.dart';
import '../../../support/platform/on_windows.dart';
import '../../../support/pump/pump_scroll_area.dart';

final Offset _onContent = scrollAreaAt.center;

void main() {
  late ScrollController controller;
  setUp(() => controller = ScrollController());
  tearDown(() => controller.dispose());

  Future<void> show(WidgetTester tester, {Axis axis = Axis.vertical}) {
    return pumpScrollArea(
      tester,
      length: 800,
      axis: axis,
      controller: controller,
    );
  }

  for (final (name, place) in [
    ('the content', _onContent),
    ('the bar', const Offset(234, 200)),
  ]) {
    testWidgets('the wheel scrolls over $name, up to the end', (tester) async {
      await show(tester);

      await turnWheel(tester, place, const Offset(0, 100));
      expect(controller.offset, 100);

      await turnWheel(tester, place, const Offset(0, -30));
      expect(controller.offset, 70);

      await turnWheel(tester, place, const Offset(0, 9000));
      expect(controller.offset, 600);
    }, variant: onWindows);

    testWidgets('two fingers scroll over $name', (tester) async {
      await show(tester);
      controller.jumpTo(300);

      await scrollWithTwoFingers(tester, place);
      await tester.pumpAndSettle();

      // The content goes with the fingers, at least as far as they do.
      expect(controller.offset, lessThanOrEqualTo(240));
    }, variant: onWindows);
  }

  testWidgets('over the bar below, the wheel goes sideways', (tester) async {
    await show(tester, axis: Axis.horizontal);

    await turnWheel(tester, const Offset(200, 214), const Offset(0, 100));
    expect(controller.offset, 100);

    await turnWheel(tester, const Offset(200, 214), const Offset(40, 0));
    expect(controller.offset, 140);
  }, variant: onWindows);

  testWidgets('with Shift, the wheel over the bar beside goes nowhere', (
    tester,
  ) async {
    await show(tester);

    await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
    await turnWheel(tester, const Offset(234, 200), const Offset(0, 100));
    await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);

    expect(controller.offset, 0);
  }, variant: onWindows);

  testWidgets('a finger drags the content, and the mouse does not', (
    tester,
  ) async {
    await show(tester);

    await tester.dragFrom(
      _onContent,
      const Offset(0, -80),
      kind: PointerDeviceKind.mouse,
    );
    await tester.pumpAndSettle();
    expect(controller.offset, 0);

    await tester.dragFrom(_onContent, const Offset(0, -80));
    await tester.pumpAndSettle();
    expect(controller.offset, 80);
  }, variant: onWindows);
}
