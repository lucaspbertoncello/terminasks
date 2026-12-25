import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/shared/focus/keyboard_focus_builder.dart';

import '../../../support/input/press_tab.dart';
import '../../../support/pump/pump_themed.dart';

/// Shows a box that says whether the focus of [outer] is shown, with a box that
/// takes the focus inside it.
Future<void> _pump(
  WidgetTester tester,
  FocusNode outer, {
  required bool isWithin,
}) {
  return pumpThemed(
    tester,
    Focus(
      focusNode: outer,
      child: KeyboardFocusBuilder(
        focusNode: outer,
        isWithin: isWithin,
        builder: (_, {required isShown}) => Column(
          children: [
            Text(isShown ? 'shown' : 'hidden'),
            const Focus(child: SizedBox.square(dimension: 20)),
          ],
        ),
      ),
    ),
  );
}

void main() {
  late FocusNode node;
  setUp(() => node = FocusNode());
  tearDown(() => node.dispose());

  testWidgets('a focus that came from a key is shown, until the mouse is '
      'used', (tester) async {
    await _pump(tester, node, isWithin: false);
    expect(find.text('hidden'), findsOneWidget);

    await pressTab(tester);
    expect(find.text('shown'), findsOneWidget);

    await tester.tapAt(const Offset(900, 900));
    await tester.pump();
    expect(find.text('hidden'), findsOneWidget);
  });

  testWidgets('the focus inside the node counts only when asked', (
    tester,
  ) async {
    await _pump(tester, node, isWithin: false);
    await pressTab(tester);
    await pressTab(tester);
    expect(find.text('hidden'), findsOneWidget);

    await _pump(tester, node, isWithin: true);
    await tester.pump();
    expect(find.text('shown'), findsOneWidget);
  });
}
