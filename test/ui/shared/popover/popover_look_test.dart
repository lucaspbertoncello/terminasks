import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';

import '../../../support/input/click_on.dart';
import '../../../support/oracle/layout_expectations.dart';
import '../../../support/pixels/capture_pixels.dart';
import '../../../support/pixels/compare_colors.dart';
import '../../../support/pixels/with_shadows.dart';
import '../../../support/pump/pump_popover.dart';

/// It makes the list as big as the filter list of today's app.
const Widget _content = SizedBox(width: 222, height: 219);

void main() {
  for (final pixelRatio in [1.25, 1.5, 1.75]) {
    testWidgets('its sides are on whole pixels at $pixelRatio', (tester) async {
      await pumpPopover(
        tester,
        const Text('casa e jardim'),
        ownerAt: const Rect.fromLTWH(40.3, 30.7, 50.1, 36),
        pixelRatio: pixelRatio,
      );

      await clickOn(tester, popoverOwner);
      await tester.pumpAndSettle();

      expectWholePixels([tester.getRect(popoverPanel)], pixelRatio);
      expect(
        tester.getSize(find.text('casa e jardim')).height,
        lessThan(30),
        reason: 'the text broke in two lines',
      );
    });
  }

  for (final tone in Tone.values) {
    testWidgets('it is a box of bg1 with a border of line2: ${tone.code}', (
      tester,
    ) async {
      final colors = clayPalette(tone);
      await pumpPopover(tester, _content, tone: tone);
      await clickOn(tester, popoverOwner);
      await tester.pumpAndSettle();

      final box = tester.widget<Container>(popoverPanel);
      final decoration = box.decoration! as BoxDecoration;
      expect(decoration.borderRadius, BorderRadius.circular(6));

      final pixels = await capturePixels(tester);
      expect(pixels.at(200, 241), isNot(colors.line2));
      expect(pixels.at(200, 242), colors.line2);
      expect(pixels.at(200, 243), colors.bg1);
      expect(pixels.at(331, 350), colors.line2);
    });
  }

  // The rows below the border of the filter list, in the photo of today's app.
  for (final (tone, rows) in const [
    (Tone.dark, {1: 0xFF161514, 8: 0xFF181716, 14: 0xFF1A1918, 23: 0xFF1C1B1A}),
    (
      Tone.light,
      {1: 0xFFE4E2DC, 8: 0xFFEAE7E1, 15: 0xFFEFEDE7, 23: 0xFFF3F1ED},
    ),
  ]) {
    testWidgets('its shadow is the one of today: ${tone.code}', (tester) async {
      await withShadows(() async {
        await pumpPopover(tester, _content, tone: tone);
        await clickOn(tester, popoverOwner);
        await tester.pumpAndSettle();
      });

      final pixels = await capturePixels(tester);
      for (final MapEntry(key: below, value: color) in rows.entries) {
        final found = pixels.at(215, 470 + below);
        expect(
          isCloseColor(found, Color(color), 2),
          isTrue,
          reason:
              '$below px below: ${colorCode(found)}, not '
              '${colorCode(Color(color))}',
        );
      }
      // Far from the list there is only the ground.
      expect(pixels.at(215, 590), clayPalette(tone).bg);
    });
  }
}
