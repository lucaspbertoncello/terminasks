import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/app_font.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/shared/floating/popover_box.dart';
import 'package:terminasks/ui/shared/shadow/browser_shadow.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';
import 'package:terminasks/ui/theme/terminal_theme_data.dart';

void main() {
  test('a popover has corners of 6 and the shadow of today', () {
    final box = popoverBox(
      TerminalThemeData(
        tone: Tone.dark,
        font: AppFont.geist,
        pixelRatio: 1,
        isMotionReduced: false,
      ),
    );

    expect(box.borderRadius, BorderRadius.circular(6));
    expect(box.boxShadow, [
      browserShadow(
        color: clayPalette(Tone.dark).shadow,
        down: 18,
        blur: 40,
        spread: -16,
      ),
    ]);
  });
}
