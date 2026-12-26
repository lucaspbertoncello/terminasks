import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/shared/panel/panel_box.dart';

import '../../../support/input/press_tab.dart';
import '../../../support/input/press_with_shift.dart';
import '../../../support/look/expect_focus_in_sight.dart';
import '../../../support/pump/pump_panel_box.dart';
import '../../../support/pump/pump_themed.dart';

// The smallest window of the app.
const Size _smallest = Size(980, 640);

// More buttons than a box of that window shows.
const int _buttons = 30;

void main() {
  testWidgets('what Tab reaches is seen whole in the box with its ring, down '
      'and up', (tester) async {
    final buttons = [
      for (var index = 0; index < _buttons; index++) testFocus(),
    ];
    await pumpThemed(
      tester,
      PanelBox(
        boxKey: const ValueKey('box'),
        title: 'atalhos',
        width: 700,
        child: Column(
          children: [
            for (final (index, focus) in buttons.indexed)
              KeyedSubtree(
                key: ValueKey('button:$index'),
                child: panelBoxButton(() {}, focusNode: focus),
              ),
          ],
        ),
      ),
      physicalSize: _smallest,
    );
    await tester.pump();

    Future<void> expectSeen(int index) async {
      await tester.pumpAndSettle();
      expectFocusInSight(
        tester,
        find.byKey(ValueKey('button:$index')),
        box: shownPanelBox,
      );
    }

    for (var index = 0; index < _buttons; index++) {
      await pressTab(tester);
      await expectSeen(index);
    }
    for (var index = _buttons - 2; index >= 0; index--) {
      await pressWithShift(tester, LogicalKeyboardKey.tab);
      await expectSeen(index);
    }
  });
}
