import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';

import '../../support/look/look_differences.dart';
import '../../support/look/today_look.dart';
import '../../support/look/written_pieces.dart';
import '../../support/pixels/capture_pixels.dart';
import '../../support/pixels/compare_colors.dart';
import '../../support/pixels/with_shadows.dart';
import '../../support/platform/on_windows.dart';
import '../../support/pump/pump_help.dart';

void main() {
  for (final tone in Tone.values) {
    testWidgets('the help is the one of today, in ${tone.code}', (
      tester,
    ) async {
      await pumpHelp(tester, tone: tone);

      final differences = await lookDifferences(
        tester,
        TodayLook.read('help'),
        tone: tone,
        // The title is below: a dash has no foot to stand on a row.
        covers: (path) => path.startsWith('help') && path != 'help/title',
      );

      expect(differences, isEmpty);
    }, variant: onWindows);

    testWidgets('its title is a faint dash before the name, in ${tone.code}', (
      tester,
    ) async {
      await pumpHelp(tester, tone: tone);

      final colors = clayPalette(tone);
      final today = TodayLook.read('help').parts['help/title']?.rect;
      final title = tester.getRect(helpPart('title'));
      expect(today, isNotNull);
      expect(title.left, moreOrLessEquals(today?.left ?? 0, epsilon: 1));
      expect(title.top, moreOrLessEquals(today?.top ?? 0, epsilon: 1));
      expect(title.width, moreOrLessEquals(today?.width ?? 0, epsilon: 1));
      expect(writtenPieces(tester, helpPart('title')), [
        ('─ ', colors.fg3, FontWeight.w400),
        ('atalhos', colors.fg, FontWeight.w600),
      ]);
    });

    testWidgets('it casts the shadow of a dialog, in ${tone.code}', (
      tester,
    ) async {
      await withShadows(() => pumpHelp(tester, tone: tone));

      final box = tester.getRect(helpPart());
      final under = (await capturePixels(tester))
          .at(box.center.dx.round(), box.bottom.round() + 8);
      expect(
        under.computeLuminance(),
        lessThan(clayPalette(tone).bg.computeLuminance()),
        reason: colorCode(under),
      );
    });
  }
}
