import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/shared/whole_columns/whole_columns.dart';

import '../../../support/oracle/layout_expectations.dart';
import '../../../support/pump/pump_themed.dart';

Finder _column(int index) => find.byKey(ValueKey(index));

Future<void> _pumpColumns(
  WidgetTester tester, {
  required List<double> shares,
  double pixelRatio = 1,
  Widget Function(Widget columns)? around,
}) {
  final columns = WholeColumns(
    shares: shares,
    gap: 10,
    children: [
      for (var index = 0; index < shares.length; index++)
        SizedBox(key: ValueKey(index), height: 20.0 + index),
    ],
  );
  return pumpThemed(
    tester,
    Align(
      alignment: Alignment.topLeft,
      child: around?.call(columns) ?? SizedBox(width: 220, child: columns),
    ),
    pixelRatio: pixelRatio,
  );
}

void main() {
  testWidgets('each column takes its share of the width less the gaps', (
    tester,
  ) async {
    await _pumpColumns(tester, shares: [2, 1, 1]);

    expect(tester.getRect(_column(0)), const Rect.fromLTWH(0, 0, 100, 20));
    expect(tester.getRect(_column(1)), const Rect.fromLTWH(110, 0, 50, 21));
    expect(tester.getRect(_column(2)), const Rect.fromLTWH(170, 0, 50, 22));
    expect(tester.getSize(find.byType(WholeColumns)), const Size(220, 22));
  });

  for (final pixelRatio in [1.0, 1.25, 1.75]) {
    testWidgets('columns that do not divide the width are on whole pixels at '
        '$pixelRatio, up to its end', (tester) async {
      await _pumpColumns(
        tester,
        shares: List.filled(7, 1),
        pixelRatio: pixelRatio,
      );

      final columns = [
        for (var index = 0; index < 7; index++) tester.getRect(_column(index)),
      ];
      expect(columns.last.right, moreOrLessEquals(220));
      expectWholePixels([
        for (final column in columns)
          Rect.fromLTRB(column.left, 0, column.right, 0),
      ], pixelRatio);
    });
  }

  testWidgets('who asks for their width before giving one hears none', (
    tester,
  ) async {
    await _pumpColumns(
      tester,
      shares: [1, 1],
      around: (columns) => IntrinsicWidth(
        child: Column(children: [const SizedBox(width: 90), columns]),
      ),
    );

    expect(tester.getSize(find.byType(WholeColumns)), const Size(90, 21));
  });

  testWidgets('asked for one height, every column has it', (tester) async {
    await _pumpColumns(
      tester,
      shares: [1, 1],
      around: (columns) =>
          SizedBox(width: 220, child: IntrinsicHeight(child: columns)),
    );

    expect(tester.getSize(_column(0)).height, 21);
    expect(tester.getSize(_column(1)).height, 21);
  });
}
