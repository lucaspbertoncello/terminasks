import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/tone.dart';

import '../../support/look/expect_bar_inside_box.dart';
import '../../support/look/today_look.dart';
import '../../support/platform/on_windows.dart';
import '../../support/pump/pump_help.dart';

void main() {
  for (final tone in Tone.values) {
    testWidgets('in the smallest window its bar stands inside the border, with '
        'the colors of today, in ${tone.code}', (tester) async {
      final look = TodayLook.read('helpSmallest', file: 'command_look.json');
      await pumpHelp(tester, tone: tone, physicalSize: look.window);

      await expectBarInsideBox(
        tester,
        box: helpPart(),
        bar: helpPart('scrollbar'),
        probes: look.parts['help/scrollbar']!.probes,
        tone: tone,
      );
    }, variant: onWindows);
  }
}
