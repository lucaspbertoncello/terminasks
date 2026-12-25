import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/board/filters/filter_box.dart';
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
}
