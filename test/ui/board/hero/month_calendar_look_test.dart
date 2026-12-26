import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/tone.dart';

import '../../../support/look/look_differences.dart';
import '../../../support/look/today_look.dart';
import '../../../support/pixels/capture_pixels.dart';
import '../../../support/pixels/compare_colors.dart';
import '../../../support/pixels/with_shadows.dart';
import '../../../support/platform/on_windows.dart';
import '../../../support/pump/pump_board.dart';
import '../../../support/pump/pump_calendar.dart';

void main() {
  for (final tone in Tone.values) {
    testWidgets('the calendar is the one of today, in ${tone.code}', (
      tester,
    ) async {
      await pumpBoard(tester, 'calendar', tone: tone);
      await clickOnDate(tester);

      final differences = await lookDifferences(
        tester,
        TodayLook.read('calendar'),
        tone: tone,
        covers: (path) => path.startsWith('calendar') || path == 'mode',
      );

      expect(differences, isEmpty);
    }, variant: onWindows);
  }

  // In the photo of today's app with notes, 8 px under the middle of the box:
  // between two cards.
  for (final (tone, color) in const [
    (Tone.dark, 0xFF181716),
    (Tone.light, 0xFFEAE8E2),
  ]) {
    testWidgets('it casts the shadow of a list, in ${tone.code}', (
      tester,
    ) async {
      await withShadows(() async {
        await pumpBoard(tester, 'calendar', tone: tone);
        await clickOnDate(tester);
      });

      final box = tester.getRect(calendarPanel);
      final found = (await capturePixels(tester))
          .at(box.center.dx.round(), box.bottom.round() + 8);
      expect(
        isCloseColor(found, Color(color), 3),
        isTrue,
        reason: '${colorCode(found)}, not ${colorCode(Color(color))}',
      );
    });
  }
}
