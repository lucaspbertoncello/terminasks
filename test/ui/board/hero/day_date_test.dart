import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/day.dart';

import '../../../support/oracle/layout_expectations.dart';
import '../../../support/pump/pump_date.dart';
import '../../../support/pump/pump_themed.dart';

const String _label = 'quinta-feira, 24 de dezembro de 2026, hoje';

final Finder _date = find.byKey(const ValueKey('date'));

void main() {
  testWidgets('as a button, it is read as the one that chooses the date', (
    tester,
  ) async {
    var presses = 0;
    await _pump(tester, onPressed: () => presses++);

    expect(
      tester.getSemantics(_date),
      isSemantics(label: 'escolher data. $_label', isButton: true),
    );
    expect(find.bySemanticsLabel('14:36'), findsNothing);
    await tester.tap(_date);
    expect(presses, 1);
  });

  testWidgets('a day that is not today does not say so', (tester) async {
    await _pump(tester, day: Day(2027, 1, 3));

    expect(find.text('hoje'), findsNothing);
    expect(find.text('janeiro de 2027'), findsOneWidget);
    expect(
      tester.getSemantics(_date),
      isSemantics(label: 'escolher data. domingo, 3 de janeiro de 2027'),
    );
  });

  for (final pixelRatio in [1.25, 1.5, 1.75]) {
    for (final day in [Day(2026, 12, 24), Day(2026, 12, 27)]) {
      testWidgets('its box fills whole pixels at $pixelRatio, on $day', (
        tester,
      ) async {
        await _pump(tester, day: day, pixelRatio: pixelRatio);

        expectWholePixels([tester.getRect(_date)], pixelRatio);
        expect(tester.takeException(), isNull);
      });
    }
  }
}

Future<void> _pump(
  WidgetTester tester, {
  Day? day,
  double pixelRatio = 1,
  VoidCallback? onPressed,
}) {
  return pumpThemed(
    tester,
    Align(
      alignment: Alignment.topLeft,
      child: measuredDate(day: day, onPressed: onPressed),
    ),
    pixelRatio: pixelRatio,
  );
}
