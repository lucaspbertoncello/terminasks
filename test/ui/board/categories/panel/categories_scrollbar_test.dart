import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/tone.dart';

import '../../../../support/look/command_scene.dart';
import '../../../../support/look/today_look.dart';
import '../../../../support/pixels/capture_pixels.dart';
import '../../../../support/pixels/compare_colors.dart';
import '../../../../support/platform/on_windows.dart';
import '../../../../support/pump/pump_categories_panel.dart';

// The comparator leaves the bar out: today's was measured with the border of
// the box, and ours stays inside it.
void main() {
  for (final tone in Tone.values) {
    testWidgets('in a low window its bar stands inside the border, with the '
        'colors of today, in ${tone.code}', (tester) async {
      final look = TodayLook.read(
        'categoriesSmallest',
        file: 'command_look.json',
      );
      final scene = commandScene();
      await pumpCategoriesPanel(
        tester,
        loggedCategoriesPanel([...scene.categories, ...scene.many]),
        tone: tone,
        physicalSize: look.window,
      );

      final box = tester.getRect(panelPart('categories'));
      final bar = tester.getRect(panelPart('scrollbar'));
      expect(
        bar,
        Rect.fromLTRB(
          box.right - 12,
          box.top + 1,
          box.right - 1,
          box.bottom - 1,
        ),
      );
      final photo = await capturePixels(tester);
      for (final probe in look.parts['categories/scrollbar']!.probes) {
        final color = photo.at(probe.at.dx.round(), probe.at.dy.round());
        final today = (tone == Tone.dark ? probe.dark : probe.light)!;
        expect(
          isCloseColor(color, today, 3),
          isTrue,
          reason: '${probe.side} at ${probe.at} is ${colorCode(color)}',
        );
      }
    }, variant: onWindows);
  }
}
