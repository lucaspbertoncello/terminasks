import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/shared/focus/focus_place.dart';
import 'package:terminasks/ui/shared/pressable/pressable.dart';

import '../../../support/input/focused_name.dart';
import '../../../support/input/press_tab.dart';
import '../../../support/input/press_with_shift.dart';
import '../../../support/pump/pump_themed.dart';

Widget _button(String name) {
  return Pressable(
    onPressed: () {},
    semanticLabel: name,
    builder: (_, _) => const SizedBox.square(dimension: 20),
  );
}

/// Two places, drawn the other way around: the first one, below, has two
/// buttons, and the second of them is on the left.
Widget _places() {
  return FocusTraversalGroup(
    policy: OrderedTraversalPolicy(),
    child: Column(
      children: [
        FocusPlace(1, child: _button('above')),
        FocusPlace(
          0,
          child: Row(
            children: [
              FocusPlace(1, child: _button('left')),
              FocusPlace(0, child: _button('right')),
            ],
          ),
        ),
      ],
    ),
  );
}

void main() {
  testWidgets('Tab goes through the places by their numbers, each one whole, '
      'and Shift+Tab comes back', (tester) async {
    await pumpThemed(tester, _places());

    final names = <String?>[];
    for (var press = 0; press < 3; press++) {
      await pressTab(tester);
      names.add(focusedName());
    }
    expect(names, ['right', 'left', 'above']);

    for (final name in ['left', 'right']) {
      await pressWithShift(tester, LogicalKeyboardKey.tab);
      await tester.pump();
      expect(focusedName(), name);
    }
  });

  testWidgets('a place that changes its number changes its turn', (
    tester,
  ) async {
    Widget row({required int first, required int second}) {
      return FocusTraversalGroup(
        policy: OrderedTraversalPolicy(),
        child: Row(
          children: [
            FocusPlace(first, child: _button('first')),
            FocusPlace(second, child: _button('second')),
          ],
        ),
      );
    }

    await pumpThemed(tester, row(first: 0, second: 1));
    await pumpThemed(tester, row(first: 1, second: 0));

    await pressTab(tester);

    expect(focusedName(), 'second');
  });
}
