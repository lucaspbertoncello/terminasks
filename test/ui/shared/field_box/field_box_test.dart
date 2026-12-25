import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/shared/field_box/field_box.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';
import 'package:terminasks/ui/theme/mix_colors.dart';
import 'package:terminasks/ui/theme/terminal_corners.dart';

import '../../../support/pixels/capture_pixels.dart';
import '../../../support/pixels/compare_colors.dart';
import '../../../support/pump/pump_themed.dart';

const Color _given = Color(0xFF00FF00);

/// Where the box starts, on each axis.
const double _at = 20;

/// A box of 100 x 38 whose ground can be captured around it.
Widget _box(Tone tone, {bool isFocused = false, bool isHovered = false}) {
  return RepaintBoundary(
    key: capturedKey,
    child: ColoredBox(
      color: clayPalette(tone).bg1,
      child: Padding(
        padding: const EdgeInsets.all(_at),
        child: Align(
          alignment: Alignment.topLeft,
          child: FieldBox(
            isFocused: isFocused,
            isHovered: isHovered,
            height: 38,
            padding: EdgeInsets.zero,
            radius: TerminalCorners.control,
            borderColor: _given,
            child: const SizedBox(width: 98),
          ),
        ),
      ),
    ),
  );
}

/// Far out, in the ring, on the border and inside, at the middle of the left
/// side.
Future<List<Color>> _across(WidgetTester tester) async {
  final photo = await capturePixels(tester);
  return [
    for (final x in [-5, -2, 0, 4]) photo.at(_at.toInt() + x, 39),
  ];
}

void main() {
  for (final tone in Tone.values) {
    final colors = clayPalette(tone);

    testWidgets('at rest it has the ground of the app and the border it was '
        'given, in ${tone.code}', (tester) async {
      await pumpThemed(tester, _box(tone), tone: tone);

      final [_, ringless, border, inside] = await _across(tester);

      expect(isCloseColor(ringless, colors.bg1, 1), isTrue);
      expect(isCloseColor(border, _given, 1), isTrue);
      expect(isCloseColor(inside, colors.bg, 1), isTrue);
    });

    testWidgets('under the mouse the border is fg3, in ${tone.code}', (
      tester,
    ) async {
      await pumpThemed(tester, _box(tone, isHovered: true), tone: tone);
      await tester.pumpAndSettle();

      final [_, ringless, border, inside] = await _across(tester);

      expect(isCloseColor(ringless, colors.bg1, 1), isTrue);
      expect(isCloseColor(border, colors.fg3, 1), isTrue);
      expect(isCloseColor(inside, colors.bg, 1), isTrue);
    });

    testWidgets('with the focus it has the border of the accent and a ring of '
        '3 px that does not tint what is inside, in ${tone.code}', (
      tester,
    ) async {
      await pumpThemed(
        tester,
        _box(tone, isFocused: true, isHovered: true),
        tone: tone,
      );
      await tester.pumpAndSettle();

      final [outside, ring, border, inside] = await _across(tester);
      final tinted = Color.alphaBlend(
        fadeColor(colors.accent, 0.18),
        colors.bg1,
      );

      expect(isCloseColor(outside, colors.bg1, 1), isTrue);
      expect(isCloseColor(ring, tinted, 1), isTrue);
      expect(isCloseColor(border, colors.accent, 1), isTrue);
      expect(isCloseColor(inside, colors.bg, 1), isTrue);
    });
  }

  testWidgets('has the height it is given, and the ring takes no room', (
    tester,
  ) async {
    for (final isFocused in [false, true]) {
      await pumpThemed(tester, _box(Tone.dark, isFocused: isFocused));
      await tester.pumpAndSettle();

      expect(tester.getSize(find.byType(FieldBox)), const Size(100, 38));
    }
  });
}
