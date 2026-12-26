import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/app_font.dart';
import 'package:terminasks/ui/theme/terminal_typography.dart';

import '../../support/fonts/load_app_fonts.dart';
import '../../support/oracle/oracle_letters.dart';
import '../../support/pixels/ink.dart';
import '../../support/platform/only_on_windows.dart';

// As today's app was measured.
const String _phrase = 'Hamburgo fazendo 0123';

// A bold made up by the engine, over one that is already bold, goes past this.
const double _mostOverToday = 1.1;

// The letters of the engine are drawn thinner than those of a browser.
const double _leastOverRegular = 1.08;

void main() {
  setUpAll(loadAppFonts);

  for (final font in AppFont.values) {
    test('${font.name} has the weights of its files, and none made up', () {
      return _expectWeightsOf(font);
    }, skip: onlyOnWindows);
  }
}

Future<void> _expectWeightsOf(AppFont font) async {
  // 16 px on a line of 24, as it was measured.
  final style = TerminalTypography(font: font).title;
  Future<int> inkOf(FontWeight weight) =>
      inkAsWritten(_phrase, style.copyWith(fontWeight: weight));

  final regular = await inkOf(FontWeight.w400);
  final today = oracleLetters(font).ink;
  for (final weight in [FontWeight.w500, FontWeight.w600, FontWeight.w700]) {
    final ink = await inkOf(weight);
    final expected = today[weight.value]!;
    expect(
      ink / regular,
      expected == 1
          ? 1
          : inInclusiveRange(_leastOverRegular, expected * _mostOverToday),
      reason: '$weight',
    );
  }
}
