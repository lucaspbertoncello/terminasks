import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/app_font.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';
import 'package:terminasks/ui/theme/terminal_tints.dart';
import 'package:terminasks/ui/theme/terminal_typography.dart';

import '../../support/look/look_part.dart';
import '../../support/look/today_look.dart';
import '../../support/pixels/color_slack.dart';
import '../../support/pixels/text_baselines.dart';

const FontFeature _tabular = FontFeature.tabularFigures();

LookPart _measured(String path) {
  return TodayLook.read('heatmap', file: 'heatmap_look.json').parts[path] ??
      (throw StateError('$path was not measured'));
}

// The row on which the letters stand in the part of today's app, from the top
// of its box. A box at half a pixel is painted from the next whole one.
int _baselineIn(String path) {
  final part = _measured(path);
  return (part.baseline ?? 0) - part.rect.top.round();
}

void main() {
  final typography = TerminalTypography(font: AppFont.geist);

  for (final tone in Tone.values) {
    test('the five levels are the ones of today in the ${tone.name} tone', () {
      final levels = TerminalTints(clayPalette(tone), tone).heatLevels;

      expect(levels, hasLength(5));
      for (final (level, color) in levels.indexed) {
        final probe = _measured('legend/level:$level').probes.single;
        final today = tone == Tone.dark ? probe.dark : probe.light;

        expect(color, isSameColorAs(today!, threshold: colorSlack));
      }
    });
  }

  // `part`: where today's app writes with the style.
  final styles = {
    'figure': (
      () => typography.figure,
      part: 'stat:1/value',
      size: 18.0,
      line: 24.0,
      weight: FontWeight.w600,
      isTabular: true,
    ),
    'compactTitle': (
      () => typography.compactTitle,
      part: 'year',
      size: 16.0,
      line: 20.0,
      weight: FontWeight.w600,
      isTabular: true,
    ),
    'spacedSmall': (
      () => typography.spacedSmall,
      part: 'categoryRow:0/name',
      size: 13.0,
      line: 24.0,
      weight: FontWeight.w400,
      isTabular: false,
    ),
  };

  for (final MapEntry(key: name, value: expected) in styles.entries) {
    final (style, :part, :size, :line, :weight, :isTabular) = expected;
    group(name, () {
      test('has its size, line and weight', () {
        final painter = TextPainter(
          text: TextSpan(text: '42', style: style()),
          textDirection: TextDirection.ltr,
        )..layout();
        addTearDown(painter.dispose);

        expect(style().fontFamily, 'Geist Mono');
        expect(style().fontSize, size);
        expect(style().fontWeight, weight);
        expect(painter.height, line);
      });

      test('stands where today app puts it, on every line', () async {
        final baseline = _baselineIn(part);

        expect(await textBaselines(style(), 'H\nH\nH'), [
          for (var row = 0; row < 3; row++) row * line.toInt() + baseline,
        ]);
      });

      test('has the features of the app, with even digits only for '
          'numbers', () {
        expect(
          style().fontFeatures,
          unorderedEquals([
            ...typography.body.fontFeatures!,
            if (isTabular) _tabular,
          ]),
        );
        expect(style().leadingDistribution, TextLeadingDistribution.even);
      });
    });
  }
}
