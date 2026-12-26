import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/shared/focus/focus_place.dart';
import 'package:terminasks/ui/shared/panel/pane_box.dart';
import 'package:terminasks/ui/shared/pressable/pressable.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';

import '../../../support/input/focused_name.dart';
import '../../../support/input/press_tab.dart';
import '../../../support/pump/pump_themed.dart';

const Key _boxKey = ValueKey('pane');

Widget _button(String name) {
  return Pressable(
    onPressed: () {},
    semanticLabel: name,
    builder: (_, _) => const SizedBox.square(dimension: 20),
  );
}

Future<void> _pump(WidgetTester tester) {
  return pumpThemed(
    tester,
    PaneBox(
      boxKey: _boxKey,
      label: 'Quintal',
      child: Column(
        children: [
          FocusPlace(1, child: _button('above')),
          FocusPlace(0, child: _button('below')),
        ],
      ),
    ),
  );
}

void main() {
  testWidgets('it is a box of a thin border with round corners, which cuts '
      'what is inside', (tester) async {
    await _pump(tester);

    final box = tester.widget<Container>(find.byKey(_boxKey));
    final decoration = box.decoration! as BoxDecoration;
    final border = decoration.border! as Border;
    expect(border.top.color, clayPalette(Tone.dark).line2);
    expect(border.top.width, 1);
    expect(decoration.borderRadius, BorderRadius.circular(6));
    final clip = tester.widget<ClipRRect>(
      find.descendant(
        of: find.byKey(_boxKey),
        matching: find.byType(ClipRRect),
      ),
    );
    expect(clip.borderRadius, BorderRadius.circular(5));
  });

  testWidgets('the screen reader hears its name', (tester) async {
    await _pump(tester);

    expect(find.bySemanticsLabel('Quintal'), findsOneWidget);
  });

  testWidgets('Tab goes through the places inside by their numbers', (
    tester,
  ) async {
    await _pump(tester);

    await pressTab(tester);
    expect(focusedName(), 'below');
    await pressTab(tester);
    expect(focusedName(), 'above');
  });
}
