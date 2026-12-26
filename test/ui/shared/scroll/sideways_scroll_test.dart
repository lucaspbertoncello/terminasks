import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/shared/scroll/sideways_scroll.dart';

import '../../../support/input/turn_wheel.dart';
import '../../../support/pump/pump_themed.dart';

/// Shows a line 400 wide, with nothing to press, in a room of 100, and gives
/// what moves it.
Future<ScrollController> _pump(
  WidgetTester tester, {
  HitTestBehavior hitTestBehavior = HitTestBehavior.opaque,
}) async {
  final controller = ScrollController();
  addTearDown(controller.dispose);
  await pumpThemed(
    tester,
    Align(
      alignment: Alignment.topLeft,
      child: SizedBox(
        width: 100,
        height: 40,
        child: SidewaysScroll(
          controller: controller,
          padding: const EdgeInsets.all(4),
          hitTestBehavior: hitTestBehavior,
          child: const SizedBox(width: 400),
        ),
      ),
    ),
    pixelRatio: 1.25,
  );
  return controller;
}

void main() {
  testWidgets('the wheel takes the line to a whole pixel, up to its end', (
    tester,
  ) async {
    final controller = await _pump(tester);
    const place = Offset(50, 20);

    await turnWheel(tester, place, const Offset(0, 33));
    // 41.25 physical pixels.
    expect(controller.offset, 32.8);

    await turnWheel(tester, place, const Offset(0, 1000));
    expect(controller.offset, 308);
  });

  testWidgets('it has no scrollbar', (tester) async {
    await _pump(tester);

    expect(find.byType(RawScrollbar), findsNothing);
  });

  testWidgets('what is empty takes the mouse only when it is asked to', (
    tester,
  ) async {
    await _pump(tester);
    expect(find.byType(SingleChildScrollView).hitTestable(), findsOneWidget);

    await _pump(tester, hitTestBehavior: HitTestBehavior.deferToChild);
    expect(find.byType(SingleChildScrollView).hitTestable(), findsNothing);
  });
}
