import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/tone.dart';

import '../../../../support/look/command_scene.dart';
import '../../../../support/look/expect_bar_inside_box.dart';
import '../../../../support/look/today_look.dart';
import '../../../../support/platform/on_windows.dart';
import '../../../../support/pump/pump_categories_panel.dart';
import '../../../../support/pump/pump_panel.dart';

void main() {
  for (final tone in Tone.values) {
    testWidgets('in a low window its bar stands inside the border, with the '
        'colors of today, in ${tone.code}', (tester) async {
      final look = TodayLook.read(
        'categoriesSmallest',
        file: 'command_look.json',
      );
      final scene = commandScene();
      await pumpPanel(
        tester,
        loggedCategoriesPanel([...scene.categories, ...scene.many]),
        tone: tone,
        physicalSize: look.window,
      );

      await expectBarInsideBox(
        tester,
        box: panelPart('categories'),
        bar: panelPart('scrollbar'),
        probes: look.parts['categories/scrollbar']!.probes,
        tone: tone,
      );
    }, variant: onWindows);
  }
}
