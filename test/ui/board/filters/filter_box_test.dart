import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/board/filters/filter_box.dart';
import 'package:terminasks/ui/theme/terminal_corners.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';

import '../../../support/pump/pump_themed.dart';

const Color _ink = Color(0xFFFF0000);

void main() {
  for (final (ratio, inset) in [(1.0, 7.0), (1.25, 7.2), (1.75, 52 / 7)]) {
    testWidgets('leaves a line of 20 px in its middle, on a whole pixel, '
        'at $ratio', (tester) async {
      late double found;
      await pumpThemed(
        tester,
        Builder(
          builder: (context) {
            found = FilterBox.insetOf(TerminalTheme.of(context).metrics);
            return const SizedBox();
          },
        ),
        pixelRatio: ratio,
      );

      expect(found, moreOrLessEquals(inset, epsilon: 0.001));
    });
  }

  testWidgets('is 36 px high, with a border of 1 around what it holds', (
    tester,
  ) async {
    await pumpThemed(
      tester,
      const Align(
        alignment: Alignment.topLeft,
        child: FilterBox(
          border: _ink,
          padding: EdgeInsets.zero,
          child: SizedBox(width: 40),
        ),
      ),
    );

    expect(tester.getSize(find.byType(FilterBox)), const Size(42, 36));
  });

  testWidgets('a lower one has its own height and corner, and its line in the '
      'middle', (tester) async {
    late double inset;
    await pumpThemed(
      tester,
      Builder(
        builder: (context) {
          final metrics = TerminalTheme.of(context).metrics;
          inset = FilterBox.insetOf(metrics, boxHeight: 28);
          return const Align(
            alignment: Alignment.topLeft,
            child: FilterBox(
              border: _ink,
              padding: EdgeInsets.zero,
              boxHeight: 28,
              corner: TerminalCorners.control,
              child: SizedBox(width: 40),
            ),
          );
        },
      ),
    );

    final box = tester.widget<DecoratedBox>(find.byType(DecoratedBox));
    final decoration = box.decoration as BoxDecoration;

    expect(tester.getSize(find.byType(FilterBox)), const Size(42, 28));
    expect(decoration.borderRadius, BorderRadius.circular(4));
    expect(inset, 3);
  });
}
