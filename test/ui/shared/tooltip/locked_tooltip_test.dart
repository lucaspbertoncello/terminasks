import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/shared/button/terminal_button.dart';
import 'package:terminasks/ui/shared/tooltip/locked_tooltip.dart';

import '../../../support/input/show_tooltip.dart';
import '../../../support/pump/pump_themed.dart';

const String _why = 'porque sim';

const Widget _locked = Align(
  alignment: Alignment.topLeft,
  child: LockedTooltip(
    why: _why,
    child: TerminalButton(label: 'fechar', onPressed: null),
  ),
);

void main() {
  testWidgets('the screen reader hears why with the control itself', (
    tester,
  ) async {
    await pumpThemed(tester, _locked);

    expect(
      tester.getSemantics(find.byType(TerminalButton)),
      isSemantics(
        label: 'fechar',
        hint: _why,
        tooltip: _why,
        isButton: true,
        hasEnabledState: true,
        isEnabled: false,
        hasTapAction: false,
      ),
    );
  });

  testWidgets('the mouse that stops on it reads why', (tester) async {
    await pumpThemed(tester, _locked);

    await showTooltip(tester, tester.getCenter(find.byType(TerminalButton)));

    expect(find.text(_why), findsOneWidget);
  });
}
