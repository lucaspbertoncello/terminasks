import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/input/click_on.dart';
import '../../../support/pump/pump_popover.dart';

const Widget _content = SizedBox(width: 222, height: 219);

/// Near the foot of a window of 1000 x 600.
const Rect _low = Rect.fromLTWH(100, 500, 120, 36);

void main() {
  testWidgets('it hangs from its owner, 4 px and a line around the content', (
    tester,
  ) async {
    await pumpPopover(tester, _content);

    await clickOn(tester, popoverOwner);
    await tester.pumpAndSettle();

    expect(
      tester.getRect(popoverPanel),
      const Rect.fromLTWH(100, 242, 232, 229),
    );
  });

  testWidgets('a line of the list may stretch to the width of the widest', (
    tester,
  ) async {
    const short = ValueKey('short');
    await pumpPopover(
      tester,
      const Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(width: 300, height: 20),
          Align(
            key: short,
            alignment: Alignment.centerLeft,
            heightFactor: 1,
            child: SizedBox(width: 20, height: 20),
          ),
        ],
      ),
    );

    await clickOn(tester, popoverOwner);
    await tester.pumpAndSettle();

    expect(tester.getSize(find.byKey(short)).width, 300);
    expect(tester.getSize(popoverPanel).width, 310);
  });

  testWidgets('it is never narrower than its owner nor than its least width', (
    tester,
  ) async {
    const small = SizedBox(width: 20, height: 20);
    await pumpPopover(tester, small);
    await clickOn(tester, popoverOwner);
    await tester.pumpAndSettle();
    expect(tester.getSize(popoverPanel).width, 120);

    await pumpPopover(tester, small, minWidth: 180);
    await tester.pumpAndSettle();
    expect(tester.getSize(popoverPanel).width, 180);
  });

  testWidgets('near the foot of the window it opens upwards, if it may', (
    tester,
  ) async {
    await pumpPopover(tester, _content, ownerAt: _low, mayOpenUpwards: true);

    await clickOn(tester, popoverOwner);
    await tester.pumpAndSettle();

    expect(
      tester.getRect(popoverPanel),
      const Rect.fromLTWH(100, 265, 232, 229),
    );
  });

  testWidgets('what does not fit scrolls inside, with no bar', (tester) async {
    const last = ValueKey('last');
    await pumpPopover(
      tester,
      const Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(width: 100, height: 700),
          SizedBox(key: last, width: 100, height: 20),
        ],
      ),
    );
    await clickOn(tester, popoverOwner);
    await tester.pumpAndSettle();
    final panel = tester.getRect(popoverPanel);
    expect(panel.bottom, 592);
    expect(tester.getRect(find.byKey(last)).top, greaterThan(592));

    final wheel = TestPointer(1, PointerDeviceKind.mouse)..hover(panel.center);
    await tester.sendEventToBinding(wheel.scroll(const Offset(0, 1000)));
    await tester.pumpAndSettle();

    expect(tester.getRect(find.byKey(last)).bottom, panel.bottom - 5);
    expect(tester.getRect(popoverPanel), panel);
    expect(find.byType(RawScrollbar), findsNothing);
  }, variant: TargetPlatformVariant.only(TargetPlatform.windows));

  testWidgets('it comes from 4 px above in 160 ms, and leaves at once', (
    tester,
  ) async {
    await pumpPopover(tester, _content);

    await clickOn(tester, popoverOwner);
    await tester.pump();
    expect(tester.getRect(popoverPanel).top, 238);
    expect(_opacity(tester), 0);

    await tester.pump(const Duration(milliseconds: 80));
    expect(tester.getRect(popoverPanel).top, inExclusiveRange(238, 242));
    expect(_opacity(tester), inExclusiveRange(0, 1));

    await tester.pump(const Duration(milliseconds: 80));
    expect(tester.getRect(popoverPanel).top, 242);
    expect(_opacity(tester), 1);

    await clickOn(tester, popoverOwner);
    await tester.pump();
    expect(popoverPanel, findsNothing);
  });

  testWidgets('with reduced motion it is there at once', (tester) async {
    await pumpPopover(tester, _content, isMotionReduced: true);

    await clickOn(tester, popoverOwner);
    await tester.pump();

    expect(tester.getRect(popoverPanel).top, 242);
    expect(_opacity(tester), 1);
  });
}

double _opacity(WidgetTester tester) {
  return tester
      .widget<Opacity>(
        find.ancestor(of: popoverPanel, matching: find.byType(Opacity)).first,
      )
      .opacity;
}
