import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/shared/popover/list_divider.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';

import '../../../support/pump/pump_themed.dart';

void main() {
  for (final pixelRatio in [1.0, 1.25, 1.5, 1.75]) {
    testWidgets('it is as high as it says at $pixelRatio', (tester) async {
      await pumpThemed(
        tester,
        const Column(children: [ListDivider()]),
        pixelRatio: pixelRatio,
      );

      final divider = find.byType(ListDivider);
      final metrics = TerminalTheme.of(tester.element(divider)).metrics;
      expect(
        tester.getSize(divider).height,
        moreOrLessEquals(ListDivider.heightIn(metrics)),
      );
    });
  }
}
