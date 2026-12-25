import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/shared/button/terminal_button.dart';
import 'package:terminasks/ui/shared/tooltip/terminal_tooltip.dart';

import '../../../support/input/show_tooltip.dart';
import '../../../support/pixels/opacity_around.dart';
import '../../../support/pump/pump_themed.dart';

const Widget _locked = Align(
  alignment: Alignment.topLeft,
  child: TerminalTooltip(
    text: 'porque sim',
    child: TerminalButton(
      label: 'fechar',
      onPressed: null,
      disabledOpacity: 0.42,
      disabledCursor: SystemMouseCursors.forbidden,
    ),
  ),
);

void main() {
  testWidgets('disabledOpacity says how much of a disabled one is seen', (
    tester,
  ) async {
    await pumpThemed(tester, _locked);

    expect(opacityAround(tester, find.text('fechar')), 0.42);
  });

  testWidgets('a disabled one takes the cursor it is given and keeps its '
      'tooltip', (tester) async {
    await pumpThemed(tester, _locked);

    await showTooltip(tester, tester.getCenter(find.byType(TerminalButton)));

    expect(
      RendererBinding.instance.mouseTracker.debugDeviceActiveCursor(1),
      SystemMouseCursors.forbidden,
    );
    expect(find.text('porque sim'), findsOneWidget);
  });
}
