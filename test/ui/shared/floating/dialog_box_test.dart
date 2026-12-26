import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/app_font.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/shared/floating/dialog_box.dart';
import 'package:terminasks/ui/shared/shadow/browser_shadow.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';
import 'package:terminasks/ui/theme/terminal_theme_data.dart';

void main() {
  test('a dialog has corners of 8 and the long shadow of today', () {
    final box = dialogBox(
      TerminalThemeData(
        tone: Tone.dark,
        font: AppFont.geist,
        pixelRatio: 1,
        isMotionReduced: false,
      ),
    );

    expect(box.borderRadius, BorderRadius.circular(8));
    expect(box.boxShadow, [
      browserShadow(
        color: clayPalette(Tone.dark).shadow,
        down: 30,
        blur: 60,
        spread: -20,
      ),
    ]);
  });
}
