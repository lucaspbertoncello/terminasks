import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';

import '../support/look/look_differences.dart';
import '../support/look/notes_exceptions.dart';
import '../support/look/today_look.dart';
import '../support/pixels/capture_pixels.dart';
import '../support/pixels/compare_colors.dart';
import '../support/pixels/with_shadows.dart';
import '../support/platform/on_windows.dart';
import '../support/pump/pump_notes.dart';

// Its color in the light was taken where it is there, and is looked at apart.
const String _markPath = 'notesButton/mark';

// Read in `list-dark.png` and `list-light.png` at (1650, 38), over the panel.
const Map<Tone, Color> _shadeToday = {
  Tone.dark: Color(0xFF232321),
  Tone.light: Color(0xFFEDEBE2),
};

void main() {
  for (final tone in Tone.values) {
    final isLight = tone == Tone.light;

    testWidgets('with the panel closed, the status bar is the one of today, in '
        '${tone.code}', (tester) async {
      await pumpNotes(tester, isOpen: false, tone: tone);

      final differences = await lookDifferences(
        tester,
        TodayLook.read('board'),
        tone: tone,
        covers: (path) =>
            path == 'mode' ||
            path == 'clock' ||
            path.startsWith('notesButton') && !(isLight && path == _markPath),
        shiftOf: (path) => Offset(
          isLight && path.startsWith('notesButton') ? shorterTone : 0,
          0,
        ),
      );

      expect(differences, isEmpty);
      // Where today's app has the middle of the mark.
      final photo = await capturePixels(tester);
      expect(photo.at(isLight ? 1803 : 1795, 1063), clayPalette(tone).accent);
    }, variant: onWindows);

    testWidgets('the shadow of the panel falls on the bar at the top, and not '
        'on the status bar, in ${tone.code}', (tester) async {
      await withShadows(() async {
        await pumpNotes(tester, tone: tone);

        final photo = await capturePixels(tester);
        final shade = photo.at(1650, 38);
        expect(
          isCloseColor(shade, _shadeToday[tone] ?? shade, 2),
          isTrue,
          reason: colorCode(shade),
        );
        expect(photo.at(1650, 1047), clayPalette(tone).bg1);
      });
    }, variant: onWindows);
  }
}
