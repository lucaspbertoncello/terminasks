import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/app_font.dart';
import 'package:terminasks/ui/theme/terminal_typography.dart';

import '../../support/fonts/field_row.dart';
import '../../support/fonts/load_app_fonts.dart';
import '../../support/fonts/styles_by_line.dart';
import '../../support/oracle/oracle_letters.dart';
import '../../support/pixels/text_baselines.dart';
import '../../support/platform/only_on_windows.dart';

// The engine and the browser round in different ways, and no height of a line
// makes up for it here: the letters stand 1 px lower than today.
const Map<AppFont, Set<String>> _lowered = {
  AppFont.jetbrains: {'16/20', '16/24', '22/28'},
  AppFont.plex: {'13/17.55', '13/18', '13/20', '13/24', '18/24'},
  AppFont.ubuntu: {'15/24'},
  AppFont.roboto: {'13/17.55'},
  AppFont.space: {'13/17.55'},
  AppFont.martian: {'13/17.55'},
};

double _heightOf(TextStyle style) {
  final painter = TextPainter(
    text: TextSpan(text: 'H', style: style),
    textDirection: TextDirection.ltr,
  )..layout();
  final height = painter.height;
  painter.dispose();
  return height;
}

void main() {
  setUpAll(loadAppFonts);

  for (final font in AppFont.values) {
    group(font.name, () {
      late TerminalTypography typography;
      setUp(() => typography = TerminalTypography(font: font));

      test('its letters stand on the row of today, or on one of the few that '
          'are 1 px lower', () async {
        final today = oracleLetters(font).rows;
        for (final MapEntry(key: line, value: style) in stylesByLine(
          typography,
        ).entries) {
          final isLowered = _lowered[font]?.contains(line) ?? false;
          expect(await textBaselines(style, 'H'), [
            today[line]! + (isLowered ? 1 : 0),
          ], reason: line);
        }
      }, skip: onlyOnWindows);

      test('the letters of a field stand where a browser centers it', () async {
        expect(await textBaselines(typography.field, 'H'), [fieldRow(font)]);
        expect(await textBaselines(typography.smallField, 'H'), [
          smallFieldRow,
        ]);
      }, skip: onlyOnWindows);

      test('the box of a text is as high as its line', () {
        final lines = {
          ...stylesByLine(typography),
          '15/24 field': typography.field,
          '13/20 field': typography.smallField,
        };
        for (final MapEntry(key: name, value: style) in lines.entries) {
          final line = double.parse(name.split('/').last.split(' ').first);
          expect(_heightOf(style), line.roundToDouble(), reason: name);
        }
      });

      test('says on which row the letters of a style stand', () async {
        for (final style in allStyles(typography)) {
          expect([typography.rowOf(style)], await textBaselines(style, 'H'));
        }
      }, skip: onlyOnWindows);
    });
  }
}
