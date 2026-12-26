import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/input/press_tab.dart';
import '../../../support/pump/pump_pressables.dart';

void main() {
  testWidgets('one that is disabled with the focus on it lets it go to who is '
      'around, and not to who had it before', (tester) async {
    final around = FocusScopeNode();
    addTearDown(around.dispose);
    var presses = 0;
    Future<void> show({required bool isEnabled}) {
      return pumpPressables(tester, [
        FocusScope(
          node: around,
          child: Column(
            children: [
              testPressable(onPressed: () => presses++),
              testPressable(onPressed: isEnabled ? () {} : null),
            ],
          ),
        ),
      ]);
    }

    await show(isEnabled: true);
    await pressTab(tester);
    await pressTab(tester);

    await show(isEnabled: false);
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);

    expect(presses, 0);
    expect(around.hasPrimaryFocus, isTrue);
  });

  testWidgets('one that is disabled leaves the focus of another alone', (
    tester,
  ) async {
    var presses = 0;
    Future<void> show({required bool isEnabled}) {
      return pumpPressables(tester, [
        testPressable(onPressed: () => presses++),
        testPressable(onPressed: isEnabled ? () {} : null),
      ]);
    }

    await show(isEnabled: true);
    await pressTab(tester);

    await show(isEnabled: false);
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);

    expect(presses, 1);
  });
}
