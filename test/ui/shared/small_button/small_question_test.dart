import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/shared/small_button/small_button.dart';
import 'package:terminasks/ui/shared/small_button/small_question.dart';

import '../../../support/input/has_focus.dart';
import '../../../support/pump/pump_themed.dart';

Future<void> _pump(
  WidgetTester tester, {
  VoidCallback? onConfirm,
  VoidCallback? onKeep,
  FocusNode? keepFocus,
}) {
  return pumpThemed(
    tester,
    Align(
      alignment: Alignment.topLeft,
      child: SmallQuestion(
        text: 'parar de repetir?',
        confirmLabel: 'parar',
        keepLabel: 'manter',
        keepFocus: keepFocus,
        onConfirm: onConfirm ?? () {},
        onKeep: onKeep ?? () {},
      ),
    ),
  );
}

void main() {
  testWidgets('asks with the two answers it is given, the one that destroys '
      'filled', (tester) async {
    await _pump(tester);

    expect(find.text('parar de repetir?'), findsOne);
    final buttons = tester.widgetList<SmallButton>(find.byType(SmallButton));
    expect(
      [for (final button in buttons) (button.label, button.kind)],
      [('parar', SmallButtonKind.confirm), ('manter', SmallButtonKind.plain)],
    );
    expect(tester.getSize(find.byType(SmallQuestion)).height, 24);
  });

  testWidgets('each answer is heard by itself, and takes the node of who uses '
      'it', (tester) async {
    final heard = <String>[];
    final keepFocus = FocusNode();
    addTearDown(keepFocus.dispose);
    await _pump(
      tester,
      keepFocus: keepFocus,
      onConfirm: () => heard.add('parar'),
      onKeep: () => heard.add('manter'),
    );

    await tester.tap(find.text('parar'), kind: PointerDeviceKind.mouse);
    await tester.tap(find.text('manter'), kind: PointerDeviceKind.mouse);
    keepFocus.requestFocus();
    await tester.pumpAndSettle();

    expect(heard, ['parar', 'manter']);
    expect(hasFocus(tester, find.byKey(const ValueKey('keep'))), isTrue);
  });
}
