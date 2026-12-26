import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/app_font.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/shared/floating/floating_box.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';
import 'package:terminasks/ui/theme/terminal_theme_data.dart';

void main() {
  for (final tone in Tone.values) {
    test('it is of bg1 with a hairline of line2: ${tone.code}', () {
      final colors = clayPalette(tone);
      final box = floatingBox(
        TerminalThemeData(
          tone: tone,
          font: AppFont.geist,
          pixelRatio: 2,
          isMotionReduced: false,
        ),
        radius: 5,
      );

      expect(box.color, colors.bg1);
      expect(box.border, Border.all(color: colors.line2, width: 1));
      expect(box.borderRadius, BorderRadius.circular(5));
      expect(box.boxShadow, isEmpty);
    });
  }

  test('its border is one whole pixel where the pixels are small', () {
    final box = floatingBox(
      TerminalThemeData(
        tone: Tone.dark,
        font: AppFont.geist,
        pixelRatio: 1.5,
        isMotionReduced: false,
      ),
      radius: 5,
    );

    expect(box.border?.top.width, closeTo(1 / 1.5, 0.0001));
  });

  test('it casts the shadow that it is given', () {
    const shadow = BoxShadow(blurRadius: 4);
    final box = floatingBox(
      TerminalThemeData(
        tone: Tone.dark,
        font: AppFont.geist,
        pixelRatio: 1,
        isMotionReduced: false,
      ),
      radius: 5,
      shadow: shadow,
    );

    expect(box.boxShadow, [shadow]);
  });
}
