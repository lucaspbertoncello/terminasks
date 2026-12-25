import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';
import 'package:terminasks/ui/theme/mix_colors.dart';

import '../../support/pixels/color_slack.dart';

/// How much of the accent is over the ground of a card, and what the browser
/// paints.
const List<({double share, Color dark, Color light})> _mixes = [
  (share: 0.24, dark: Color(0xFF523C33), light: Color(0xFFF3D8CF)),
  (share: 0.46, dark: Color(0xFF774D3E), light: Color(0xFFE7B6A5)),
  (share: 0.72, dark: Color(0xFFA5614A), light: Color(0xFFD68C73)),
];

void main() {
  for (final (:share, :dark, :light) in _mixes) {
    for (final tone in Tone.values) {
      test('$share of the accent over a card is the one of today, '
          'in ${tone.code}', () {
        final colors = clayPalette(tone);

        expect(
          mixColors(colors.accent, share, colors.bg2),
          isSameColorAs(
            tone == Tone.dark ? dark : light,
            threshold: colorSlack,
          ),
        );
      });
    }
  }

  test('all of a color, or nothing of it, leaves one of the two', () {
    const clay = Color(0xFFD97757);
    const white = Color(0xFFFFFFFF);

    expect(
      mixColors(clay, 1, white),
      isSameColorAs(clay, threshold: colorSlack),
    );
    expect(
      mixColors(clay, 0, white),
      isSameColorAs(white, threshold: colorSlack),
    );
  });

  test('a faded color is the same one, less opaque', () {
    const clay = Color.from(alpha: 1, red: 0.85, green: 0.47, blue: 0.34);

    expect(fadeColor(clay, 0.32), isSameColorAs(clay.withValues(alpha: 0.32)));
    expect(
      fadeColor(clay.withValues(alpha: 0.5), 0.5),
      isSameColorAs(clay.withValues(alpha: 0.25)),
    );
  });
}
