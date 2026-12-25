import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/input/turn_wheel.dart';
import '../../../support/platform/on_windows.dart';
import '../../../support/pump/pump_scroll_area.dart';

final Offset _onContent = scrollAreaAt.center;

void main() {
  late ScrollController controller;
  setUp(() => controller = ScrollController());
  tearDown(() => controller.dispose());

  Future<void> show(
    WidgetTester tester, {
    double pixelRatio = 1.25,
    double length = 800,
  }) {
    return pumpScrollArea(
      tester,
      length: length,
      pixelRatio: pixelRatio,
      controller: controller,
    );
  }

  /// How far the content is, in physical pixels.
  double physical([double pixelRatio = 1.25]) => controller.offset * pixelRatio;

  testWidgets('the wheel stops on the nearest whole pixel', (tester) async {
    await show(tester);

    await turnWheel(tester, _onContent, const Offset(0, 33.4));

    // 41.75 pixels.
    expect(physical(), moreOrLessEquals(42));
  }, variant: onWindows);

  testWidgets('a finger that flings it stops on a whole pixel', (tester) async {
    await show(tester);

    await tester.flingFrom(_onContent, const Offset(0, -61), 700);
    await tester.pumpAndSettle();

    expect(controller.offset, greaterThan(61));
    expect(physical(), moreOrLessEquals(physical().roundToDouble()));
  }, variant: onWindows);

  testWidgets('while two fingers move it, no step is lost', (tester) async {
    await show(tester);
    final fingers = await tester.createGesture(
      kind: PointerDeviceKind.trackpad,
    );
    await fingers.panZoomStart(_onContent);
    await fingers.panZoomUpdate(_onContent, pan: const Offset(0, -30));
    await tester.pump();
    final start = controller.offset;

    // Each step is less than half a pixel.
    for (var step = 1; step <= 40; step++) {
      await fingers.panZoomUpdate(_onContent, pan: Offset(0, -30 - step * .25));
      await tester.pump();
    }

    expect(controller.offset - start, moreOrLessEquals(10));
    await fingers.panZoomEnd();
    await tester.pumpAndSettle();
  }, variant: onWindows);

  testWidgets('dragging the block stays on whole pixels', (tester) async {
    await show(tester);

    // 7 px of the block are 28 of the content: 35 pixels.
    await tester.dragFrom(
      const Offset(234, 45),
      const Offset(0, 7.1),
      kind: PointerDeviceKind.mouse,
    );

    expect(physical(), moreOrLessEquals(physical().roundToDouble()));
    expect(controller.offset, moreOrLessEquals(28.4, epsilon: 0.5));
  }, variant: onWindows);

  testWidgets('it stops before the end when the end is not whole', (
    tester,
  ) async {
    // 600.5 to scroll, or 750.625 pixels.
    await show(tester, length: 800.5);

    await turnWheel(tester, _onContent, const Offset(0, 9000));

    expect(physical(), moreOrLessEquals(750));
  }, variant: onWindows);

  testWidgets('it follows the window to a screen of another scale', (
    tester,
  ) async {
    await show(tester, pixelRatio: 1);
    await turnWheel(tester, _onContent, const Offset(0, 33));
    expect(controller.offset, 33);

    await show(tester);
    await tester.pumpAndSettle();
    // 14 pixels, the nearest to 11 px.
    expect(tester.getSize(scrollbarOf).width, moreOrLessEquals(11.2));
    await turnWheel(tester, _onContent, const Offset(0, 10.5));

    expect(physical(), moreOrLessEquals(physical().roundToDouble()));
  }, variant: onWindows);
}
