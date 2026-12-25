import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';
import 'package:terminasks/ui/theme/terminal_colors.dart';

import '../../support/oracle/oracle.dart';

void main() {
  for (final tone in Tone.values) {
    group('in the ${tone.name} tone', () {
      final expected = oracleColors(tone);
      final actual = _byName(clayPalette(tone));

      test('the theme has the same colors as the app of today', () {
        expect(actual.keys, unorderedEquals(expected.keys));
      });

      for (final MapEntry(key: name, value: color) in expected.entries) {
        test('$name is the one of today', () {
          expect(actual[name], isSameColorAs(color, threshold: 0.001));
        });
      }
    });
  }
}

Map<String, Color> _byName(TerminalColors colors) {
  return {
    'bg': colors.bg,
    'bg1': colors.bg1,
    'bg2': colors.bg2,
    'bg3': colors.bg3,
    'line': colors.line,
    'line2': colors.line2,
    'fg': colors.fg,
    'fg2': colors.fg2,
    'fg3': colors.fg3,
    'blue': colors.blue,
    'cyan': colors.cyan,
    'green': colors.green,
    'yellow': colors.yellow,
    'orange': colors.orange,
    'red': colors.red,
    'violet': colors.violet,
    'pink': colors.pink,
    'accent': colors.accent,
    'onAccent': colors.onAccent,
    'brand': colors.brand,
    'lateLine': colors.lateLine,
    'shadow': colors.shadow,
    'scrim': colors.scrim,
    'hot': colors.hot,
    'onHot': colors.onHot,
    'spark': colors.spark,
  };
}
