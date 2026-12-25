import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/shared/button/arrow_button.dart';

import '../../../support/pump/pump_themed.dart';

void main() {
  testWidgets('it is as large as its room and says its name, not its glyph', (
    tester,
  ) async {
    var presses = 0;
    await pumpThemed(
      tester,
      Align(
        alignment: Alignment.topLeft,
        child: SizedBox.square(
          dimension: 28,
          child: ArrowButton(
            '»',
            semanticLabel: 'Próximo mês',
            onPressed: () => presses++,
          ),
        ),
      ),
    );

    await tester.tapAt(const Offset(26, 26));

    expect(presses, 1);
    expect(
      tester.getSemantics(find.byType(ArrowButton)),
      isSemantics(label: 'Próximo mês', isButton: true),
    );
  });
}
