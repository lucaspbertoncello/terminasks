import 'dart:ui' show SemanticsRole;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/shared/floating/dialog_place.dart';

import '../../../support/pump/pump_themed.dart';

const Key _child = ValueKey('child');

Future<void> _pump(WidgetTester tester, {required Size physicalSize}) {
  return pumpThemed(
    tester,
    const DialogPlace(
      name: 'Atalhos',
      width: 600,
      mostOfHeight: 0.5,
      child: SizedBox(key: _child, height: 2000),
    ),
    physicalSize: physicalSize,
  );
}

void main() {
  testWidgets('its child is in the middle, with its width and at most its part '
      'of the height', (tester) async {
    await _pump(tester, physicalSize: const Size(1000, 800));

    expect(
      tester.getRect(find.byKey(_child)),
      const Rect.fromLTWH(200, 200, 600, 400),
    );
  });

  testWidgets('in a narrow window it stays 16 px from each side', (
    tester,
  ) async {
    await _pump(tester, physicalSize: const Size(400, 800));

    final child = tester.getRect(find.byKey(_child));
    expect((child.left, child.right), (16, 384));
  });

  testWidgets('it is read as a dialog with its name', (tester) async {
    await _pump(tester, physicalSize: const Size(1000, 800));

    expect(
      tester.getSemantics(find.bySemanticsLabel('Atalhos')),
      isSemantics(label: 'Atalhos', role: SemanticsRole.dialog),
    );
  });
}
