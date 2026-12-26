import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/shared/popover/popover_entrance.dart';

import '../../../support/input/click_on.dart';
import '../../../support/pixels/opacity_around.dart';
import '../../../support/pump/pump_popover.dart';

/// Near the foot of a window of 1000 x 600.
const Rect _low = Rect.fromLTWH(100, 400, 120, 36);

void main() {
  testWidgets('one that opened upwards stands on its foot and grows upwards, '
      'also when it gets lower', (tester) async {
    final height = ValueNotifier<double>(60);
    addTearDown(height.dispose);
    await pumpPopover(
      tester,
      _Growing(height),
      ownerAt: _low,
      mayOpenUpwards: true,
      roomNeeded: 300,
    );
    await clickOn(tester, popoverOwner);
    await tester.pumpAndSettle();
    expect(
      tester.getRect(popoverPanel),
      const Rect.fromLTWH(100, 324, 120, 70),
    );

    for (final (now, top) in [(200.0, 184.0), (20.0, 364.0)]) {
      height.value = now;
      await tester.pump();

      expect(tester.getRect(popoverPanel).top, top);
      expect(tester.getRect(popoverPanel).bottom, 394);
    }
  });

  testWidgets('one that opened below stays there when it grows', (
    tester,
  ) async {
    final height = ValueNotifier<double>(60);
    addTearDown(height.dispose);
    // Nothing says the room it needs: it is what is in it that decides.
    await pumpPopover(
      tester,
      _Growing(height),
      ownerAt: _low,
      mayOpenUpwards: true,
    );
    await clickOn(tester, popoverOwner);
    await tester.pumpAndSettle();
    expect(tester.getRect(popoverPanel).top, 442);

    height.value = 300;
    await tester.pump();

    expect(tester.getRect(popoverPanel).top, 442);
    expect(tester.getRect(popoverPanel).bottom, 592);
  });

  testWidgets('it decides the side again when it opens again', (tester) async {
    final height = ValueNotifier<double>(60);
    addTearDown(height.dispose);
    await pumpPopover(
      tester,
      _Growing(height),
      ownerAt: _low,
      mayOpenUpwards: true,
    );
    await clickOn(tester, popoverOwner);
    await tester.pumpAndSettle();
    await clickOn(tester, popoverOwner);
    await tester.pump();

    height.value = 300;
    await clickOn(tester, popoverOwner);
    await tester.pumpAndSettle();

    expect(tester.getRect(popoverPanel).bottom, 394);
  });

  testWidgets('the padding and the indent are the ones that are asked', (
    tester,
  ) async {
    const content = ValueKey('content');
    await pumpPopover(
      tester,
      const SizedBox(key: content, width: 200, height: 50),
      padding: const EdgeInsets.fromLTRB(12, 10, 14, 16),
      indent: 4,
    );

    await clickOn(tester, popoverOwner);
    await tester.pumpAndSettle();

    expect(
      tester.getRect(popoverPanel),
      const Rect.fromLTWH(104, 242, 228, 78),
    );
    expect(
      tester.getRect(find.byKey(content)),
      const Rect.fromLTWH(117, 253, 200, 50),
    );
  });

  testWidgets('it ends where its owner ends, when that is asked', (
    tester,
  ) async {
    await pumpPopover(
      tester,
      const SizedBox(width: 240, height: 50),
      ownerAt: const Rect.fromLTWH(600, 200, 120, 36),
      alignsRight: true,
    );

    await clickOn(tester, popoverOwner);
    await tester.pumpAndSettle();

    expect(
      tester.getRect(popoverPanel),
      const Rect.fromLTWH(470, 242, 250, 60),
    );
  });

  testWidgets('it comes in the time, from the height and in the size that are '
      'asked', (tester) async {
    await pumpPopover(
      tester,
      const SizedBox(width: 190, height: 90),
      entrance: const PopoverEntrance(
        time: Duration(milliseconds: 240),
        way: 6,
        scale: 0.5,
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
      entrance: const PopoverEntrance(
        time: Duration(milliseconds: 240),
        way: 0,
        scale: 0.5,
        from: Alignment.topLeft,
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

class _Growing extends StatelessWidget {
  const _Growing(this.height);

  final ValueNotifier<double> height;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: height,
      builder: (_, height, _) => SizedBox(width: 50, height: height),
    );
  }
}
