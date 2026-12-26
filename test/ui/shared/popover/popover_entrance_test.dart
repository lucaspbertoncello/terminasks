import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/shared/popover/popover_entrance.dart';

import '../../../support/input/click_on.dart';
import '../../../support/pixels/opacity_around.dart';
import '../../../support/pump/pump_popover.dart';

void main() {
  testWidgets('it comes in the time, from the height and in the size that are '
      'asked', (tester) async {
    await pumpPopover(
      tester,
      const SizedBox(width: 190, height: 90),
      shape: const PopoverShape(
        entrance: PopoverEntrance(
          time: Duration(milliseconds: 240),
          way: 6,
          scale: 0.5,
        ),
      ),
    );

    await clickOn(tester, popoverOwner);
    await tester.pump();
    // Half as large around its middle, which is 6 px higher.
    expect(
      tester.getRect(popoverPanel),
      const Rect.fromLTWH(150, 261, 100, 50),
    );
    expect(opacityAround(tester, popoverPanel), 0);

    await tester.pump(const Duration(milliseconds: 160));
    expect(tester.getRect(popoverPanel).width, inExclusiveRange(100, 200));
    expect(opacityAround(tester, popoverPanel), inExclusiveRange(0, 1));

    await tester.pump(const Duration(milliseconds: 80));
    expect(
      tester.getRect(popoverPanel),
      const Rect.fromLTWH(100, 242, 200, 100),
    );
  });

  testWidgets('it grows from the corner that is asked', (tester) async {
    await pumpPopover(
      tester,
      const SizedBox(width: 190, height: 90),
      shape: const PopoverShape(
        entrance: PopoverEntrance(
          time: Duration(milliseconds: 240),
          way: 0,
          scale: 0.5,
          from: Alignment.topLeft,
        ),
      ),
    );

    await clickOn(tester, popoverOwner);
    await tester.pump();
    expect(
      tester.getRect(popoverPanel),
      const Rect.fromLTWH(100, 242, 100, 50),
    );

    await tester.pump(const Duration(milliseconds: 240));
    expect(
      tester.getRect(popoverPanel),
      const Rect.fromLTWH(100, 242, 200, 100),
    );
  });
}
