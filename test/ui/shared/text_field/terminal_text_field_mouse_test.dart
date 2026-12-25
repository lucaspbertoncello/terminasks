import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/pump/pump_field.dart';

final TargetPlatformVariant _windows = TargetPlatformVariant.only(
  TargetPlatform.windows,
);

void main() {
  testWidgets('a click puts the cursor where it was, and the focus', (
    tester,
  ) async {
    final field = await pumpField(tester, text: 'comprar pão');

    // Past the middle of the fourth letter: after it.
    await tester.tapAt(
      letterAt(3) + const Offset(2, 0),
      kind: PointerDeviceKind.mouse,
    );
    await tester.pump();

    expect(field.focus.hasFocus, isTrue);
    expect(field.text.selection.isCollapsed, isTrue);
    expect(field.text.selection.baseOffset, 4);
  }, variant: _windows);

  testWidgets('two clicks select the word', (tester) async {
    final field = await pumpField(tester, text: 'comprar pão');

    for (var clicks = 0; clicks < 2; clicks++) {
      await tester.tapAt(letterAt(2), kind: PointerDeviceKind.mouse);
      await tester.pump(kDoubleTapMinTime);
    }

    expect(_selected(field), 'comprar');
    await tester.pump(kDoubleTapTimeout);
  }, variant: _windows);

  testWidgets('dragging selects what it goes over', (tester) async {
    final field = await pumpField(tester, text: 'comprar pão');

    final mouse = await tester.startGesture(
      letterAt(2) - const Offset(2, 0),
      kind: PointerDeviceKind.mouse,
    );
    await tester.pump();
    await mouse.moveTo(letterAt(5));
    await tester.pump();
    await mouse.moveTo(letterAt(8) - const Offset(2, 0));
    await tester.pump();
    await mouse.up();
    await tester.pumpAndSettle();

    expect(_selected(field), 'mprar ');
  }, variant: _windows);

  testWidgets('a click outside takes the focus away', (tester) async {
    final field = await pumpField(tester, text: 'comprar pão');
    await tester.tapAt(letterAt(2), kind: PointerDeviceKind.mouse);
    await tester.pump();

    await tester.tapAt(const Offset(900, 600), kind: PointerDeviceKind.mouse);
    await tester.pump();

    expect(field.focus.hasFocus, isFalse);
  }, variant: _windows);
}

String _selected(ShownField field) {
  return field.text.selection.textInside(field.text.text);
}
