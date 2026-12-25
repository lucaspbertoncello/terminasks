import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/views/app_view.dart';
import 'package:terminasks/ui/theme/terminal_corners.dart';

import '../../support/input/click_on.dart';
import '../../support/input/focus_ring.dart';
import '../../support/input/press_tab.dart';
import '../../support/pump/pump_view_switcher.dart';

void main() {
  testWidgets('asks for the view that is clicked, also for the one that is '
      'shown already', (tester) async {
    final switcher = await pumpViewSwitcher(tester);

    await clickOn(tester, viewOption(AppView.agenda));
    await clickOn(tester, viewOption(AppView.board));

    expect(switcher.asks, [AppView.agenda, AppView.board]);
  });

  testWidgets('Tab reaches each view, whose ring follows its corners, and '
      'Enter asks for it', (tester) async {
    final switcher = await pumpViewSwitcher(tester);

    await pressTab(tester);
    await pressTab(tester);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);

    expect(switcher.asks, [AppView.agenda]);
    expect(focusRing, findsOneWidget);
    expect(
      focusRing,
      paints..drrect(
        // 2 px away from the option, so their radius is added to its own.
        inner: RRect.fromRectAndRadius(
          Offset.zero & tester.getSize(viewOption(AppView.agenda)),
          const Radius.circular(TerminalCorners.control),
        ).inflate(2),
      ),
    );
  });

  testWidgets('tells the screen reader the group and which view is the '
      'chosen one', (tester) async {
    await pumpViewSwitcher(tester, shown: AppView.agenda);

    final group = find.semantics.byLabel('Visualização');
    expect(group, findsOne);
    expect(group.evaluate().single.childrenCount, AppView.values.length);
    for (final view in AppView.values) {
      expect(
        tester.getSemantics(viewOption(view)),
        isSemantics(
          label: view.label,
          hasToggledState: true,
          isToggled: view == AppView.agenda,
          hasTapAction: true,
          isFocusable: true,
        ),
      );
    }
  });

  for (final ratio in [1.25, 1.5, 1.75]) {
    testWidgets('its boxes start and end on whole pixels at $ratio, with the '
        'same room above and below the marker', (tester) async {
      await pumpViewSwitcher(tester, pixelRatio: ratio);

      final box = tester.getRect(find.byKey(const ValueKey('views')));
      final marker = tester.getRect(viewMarker);
      for (final rect in [
        box,
        marker,
        for (final view in AppView.values) tester.getRect(viewOption(view)),
      ]) {
        for (final side in [rect.left, rect.top, rect.right, rect.bottom]) {
          final at = side * ratio;
          expect(at, moreOrLessEquals(at.roundToDouble(), epsilon: 0.01));
        }
      }
      expect(
        marker.top - box.top,
        moreOrLessEquals(box.bottom - marker.bottom, epsilon: 1 / ratio),
      );
    });
  }
}
