import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/pump/pump_popover.dart';

/// What a frame paints when nothing changed.
Future<List<Type>> _paintedByAFrame(WidgetTester tester) async {
  final painted = <Type>[];
  debugOnProfilePaint = (object) => painted.add(object.runtimeType);
  await tester.pump();
  debugOnProfilePaint = null;
  return painted;
}

void main() {
  testWidgets('while it is closed, a frame of something else paints nothing', (
    tester,
  ) async {
    await pumpPopover(tester, const SizedBox(width: 100, height: 40));
    expect(await _paintedByAFrame(tester), isEmpty);

    await tester.tap(popoverOwner);
    await tester.pumpAndSettle();
    expect(popoverPanel, findsOneWidget);

    await tester.tap(popoverOwner);
    await tester.pumpAndSettle();
    expect(popoverPanel, findsNothing);
    expect(await _paintedByAFrame(tester), isEmpty);
  });
}
