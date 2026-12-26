import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/app_font.dart';
import 'package:terminasks/ui/theme/character_width.dart';
import 'package:terminasks/ui/theme/font_measures.dart';
import 'package:terminasks/ui/theme/terminal_typography.dart';

import '../../support/fonts/load_app_fonts.dart';
import '../../support/oracle/oracle_letters.dart';

const double _slack = 0.002;

void main() {
  setUpAll(loadAppFonts);

  // What the file of each font says, over the size of the letters.
  const expected = {
    AppFont.geist: (ascent: 1.005, descent: 0.295),
    AppFont.jetbrains: (ascent: 1.02, descent: 0.3),
    AppFont.plex: (ascent: 1.025, descent: 0.275),
    AppFont.fira: (ascent: 0.99, descent: 0.322),
    AppFont.source: (ascent: 0.984, descent: 0.273),
    AppFont.roboto: (ascent: 1.048, descent: 0.271),
    AppFont.space: (ascent: 1.12, descent: 0.361),
    AppFont.inconsolata: (ascent: 0.859, descent: 0.19),
    AppFont.ubuntu: (ascent: 0.83, descent: 0.17),
    AppFont.martian: (ascent: 1.0, descent: 0.2),
  };

  for (final font in AppFont.values) {
    test('${font.name} goes above and below its row as its file says', () {
      final body = TerminalTypography(font: font).body;
      final measures = fontMeasures(body);

      expect(measures.ascent, closeTo(expected[font]!.ascent, _slack));
      expect(measures.descent, closeTo(expected[font]!.descent, _slack));
    });

    test('a character of ${font.name} is as wide as in a browser', () {
      final body = TerminalTypography(font: font).body;

      expect(
        characterWidth(body) / body.fontSize!,
        closeTo(oracleLetters(font).width, _slack),
      );
    });
  }

  test('the size and the line of the style do not count', () {
    final typography = TerminalTypography(font: AppFont.plex);

    expect(fontMeasures(typography.hour), fontMeasures(typography.keyName));
  });
}
