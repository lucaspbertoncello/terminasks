import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/shared/small_button/small_button.dart';

import '../../../support/input/focus_ring.dart';
import '../../../support/input/press_tab.dart';
import '../../../support/pump/pump_small_button.dart';

final Finder _chip = find.byType(SmallButton);

void main() {
  testWidgets('a click and Enter press it, and Tab shows the ring', (
    tester,
  ) async {
    var presses = 0;
    await pumpSmallButton(tester, onPressed: () => presses++);

    await tester.tap(_chip, kind: PointerDeviceKind.mouse);
    expect(presses, 1);

    await pressTab(tester);
    expect(focusRing, findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    expect(presses, 2);
  });

  testWidgets('takes the focus of who has to give it', (tester) async {
    var presses = 0;
    final focus = FocusNode();
    addTearDown(focus.dispose);
    await pumpSmallButton(tester, focusNode: focus, onPressed: () => presses++);

    focus.requestFocus();
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);

    expect(presses, 1);
  });

  testWidgets('says its label, or what it is told to say', (tester) async {
    await pumpSmallButton(tester);
    expect(
      tester.getSemantics(_chip),
      isSemantics(label: 'excluir', isButton: true),
    );

    await pumpSmallButton(tester, semanticLabel: 'Excluir a nota mudança');
    expect(
      tester.getSemantics(_chip),
      isSemantics(label: 'Excluir a nota mudança', isButton: true),
    );
  });
}
