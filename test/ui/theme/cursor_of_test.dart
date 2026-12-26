import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/app_font.dart';
import 'package:terminasks/ui/theme/terminal_typography.dart';

import '../../support/fonts/cursor_reach.dart';
import '../../support/fonts/field_row.dart';
import '../../support/fonts/load_app_fonts.dart';

void main() {
  setUpAll(loadAppFonts);

  for (final font in AppFont.values) {
    test('in ${font.name}, a cursor goes from the top of its letters to the '
        'bottom of them, and not of the line', () {
      final typography = TerminalTypography(font: font);
      final body = cursorReach(font, size: 15);
      final small = cursorReach(font, size: 13);

      expect(typography.cursorOf(typography.field), (
        top: fieldRow(font) - body.above,
        height: body.above + body.below,
      ));
      expect(typography.cursorOf(typography.smallField), (
        top: smallFieldRow - small.above,
        height: small.above + small.below,
      ));
      expect(typography.cursorOf(typography.body), (
        top: typography.rowOf(typography.body) - body.above,
        height: body.above + body.below,
      ));
    });
  }

  test('in the font of today, it is the one of the photos', () {
    final typography = TerminalTypography(font: AppFont.geist);

    expect(typography.cursorOf(typography.field), (top: 3, height: 19));
    expect(typography.cursorOf(typography.smallField), (top: 2, height: 17));
    expect(typography.cursorOf(typography.body), (top: 2, height: 19));
    expect(typography.cursorOf(typography.title).height, 21);
  });

  test('a style with no line has no cursor', () {
    final typography = TerminalTypography(font: AppFont.geist);

    expect(
      () => typography.cursorOf(const TextStyle(fontSize: 15)),
      throwsArgumentError,
    );
  });
}
