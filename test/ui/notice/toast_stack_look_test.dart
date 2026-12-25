import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';

import '../../support/look/look_differences.dart';
import '../../support/look/today_look.dart';
import '../../support/oracle/layout_expectations.dart';
import '../../support/pixels/capture_pixels.dart';
import '../../support/pixels/compare_colors.dart';
import '../../support/pixels/with_shadows.dart';
import '../../support/pump/pump_toasts.dart';

void main() {
  final look = TodayLook.read('toast');
  final text = look.parts['toast']!.own!;

  for (final tone in Tone.values) {
    testWidgets('it looks like the one of today: ${tone.code}', (tester) async {
      await pumpToasts(tester, [(id: 1, text: text)], tone: tone);
      await tester.pumpAndSettle();

      expect(
        await lookDifferences(
          tester,
          look,
          tone: tone,
          covers: (path) => path == 'toast',
        ),
        isEmpty,
      );
    });
  }

  // The rows below its border, in the photo of today's app.
  for (final (tone, rows) in const [
    (Tone.dark, {1: 0xFF1A1918, 5: 0xFF1B1A19, 12: 0xFF1C1B1A}),
    (Tone.light, {1: 0xFFEFEEE8, 6: 0xFFF1EFEA, 14: 0xFFF4F2EE}),
  ]) {
    testWidgets('its shadow is the one of today: ${tone.code}', (tester) async {
      await withShadows(() async {
        await pumpToasts(tester, [(id: 1, text: text)], tone: tone);
        await tester.pumpAndSettle();
      });

      final pixels = await capturePixels(tester);
      for (final MapEntry(key: below, value: color) in rows.entries) {
        final found = pixels.at(960, 1031 + below);
        expect(
          isCloseColor(found, Color(color), 2),
          isTrue,
          reason:
              '$below px below: ${colorCode(found)}, not '
              '${colorCode(Color(color))}',
        );
      }
      expect(pixels.at(960, 900), clayPalette(tone).bg);
    });
  }

  for (final pixelRatio in [1.25, 1.5, 1.75]) {
    testWidgets('its sides are on whole pixels at $pixelRatio', (tester) async {
      await pumpToasts(tester, const [
        (id: 1, text: 'tarefa criada'),
        (id: 2, text: 'tarefa concluída'),
      ], pixelRatio: pixelRatio);
      await tester.pumpAndSettle();

      expectWholePixels([
        for (final toast in tester.widgetList(shownToasts))
          tester.getRect(find.byWidget(toast)),
      ], pixelRatio);
    });
  }
}
