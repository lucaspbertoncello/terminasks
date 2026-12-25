import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/tone.dart';

import 'oracle.dart';

void main() {
  test('the colors have the names of the theme', () {
    final colors = oracleColors(Tone.dark);

    expect(colors, hasLength(26));
    expect(colors['bg1'], const Color(0xFF262624));
    expect(colors['onAccent'], const Color(0xFF1F1E1D));
    expect(oracleColors(Tone.light)['bg1'], const Color(0xFFF2F0E8));
  });

  test('the clock labels keep their moment', () {
    final labels = oracleClockLabels();

    expect(labels, hasLength(23));
    expect(labels.last, (
      now: DateTime(2026, 12, 24, 14, 36),
      label: 'qui 24 dez 14:36',
    ));
  });

  test('the layout is read as left, top, width and height', () {
    final dark = oracleLayout(Tone.dark);

    expect(dark, hasLength(10));
    expect(dark['brandMark'], const Rect.fromLTWH(16, 10, 23, 20));
    expect(
      oracleLayout(Tone.light)['toneName'],
      const Rect.fromLTWH(1858.77, 1053.5, 39, 20),
    );
  });
}
