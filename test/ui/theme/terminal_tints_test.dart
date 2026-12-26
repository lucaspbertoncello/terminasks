import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';
import 'package:terminasks/ui/theme/terminal_tints.dart';

import '../../support/pixels/color_slack.dart';

/// The derived colors of the browser: the opaque ones, already mixed.
Map<String, Color> _today(Tone tone) {
  final colors = clayPalette(tone);
  final accent = colors.accent;
  final onAccent = colors.onAccent;
  final isDark = tone == Tone.dark;
  return {
    'selection': accent.withValues(alpha: 0.32),
    'struckLine': colors.fg3.withValues(alpha: 0.7),
    'focusRing': accent.withValues(alpha: 0.18),
    'cursorRing': accent.withValues(alpha: 0.16),
    'primaryHover': Color(isDark ? 0xFFE08B6F : 0xFFA24F31),
    'primaryKeyBorder': onAccent.withValues(alpha: 0.38),
    'primaryKeyGround': onAccent.withValues(alpha: 0.1),
    'doingCells': Color(isDark ? 0xFF667A65 : 0xFF8DA888),
    'activeFilterBorder': Color(isDark ? 0xFF95614E : 0xFFCA9076),
    'activeFilterGround': accent.withValues(alpha: 0.09),
    'lateDotOnAccent': Color(isDark ? 0xFFB4322F : 0xFFFFD9D4),
    'chosenPreset': accent.withValues(alpha: 0.14),
    'chosenLength': onAccent.withValues(alpha: 0.7),
    'createBorder': accent.withValues(alpha: 0.55),
    'createGround': accent.withValues(alpha: 0.13),
    'litCellLine': colors.fg.withValues(alpha: 0.26),
    'struckNote': colors.fg3.withValues(alpha: 0.6),
    'linkLine': accent.withValues(alpha: 0.55),
    'linkGround': accent.withValues(alpha: 0.12),
    'linkArrowGround': accent.withValues(alpha: 0.16),
  };
}

void main() {
  for (final tone in Tone.values) {
    group('in the ${tone.name} tone', () {
      final tints = _byName(TerminalTints(clayPalette(tone), tone));

      for (final MapEntry(key: name, value: color) in _today(tone).entries) {
        test('$name is the one of today', () {
          expect(tints[name], isSameColorAs(color, threshold: colorSlack));
        });
      }
    });
  }
}

Map<String, Color> _byName(TerminalTints tints) {
  return {
    'selection': tints.selection,
    'struckLine': tints.struckLine,
    'focusRing': tints.focusRing,
    'cursorRing': tints.cursorRing,
    'primaryHover': tints.primaryHover,
    'primaryKeyBorder': tints.primaryKeyBorder,
    'primaryKeyGround': tints.primaryKeyGround,
    'doingCells': tints.doingCells,
    'activeFilterBorder': tints.activeFilterBorder,
    'activeFilterGround': tints.activeFilterGround,
    'lateDotOnAccent': tints.lateDotOnAccent,
    'chosenPreset': tints.chosenPreset,
    'chosenLength': tints.chosenLength,
    'createBorder': tints.createBorder,
    'createGround': tints.createGround,
    'litCellLine': tints.litCellLine,
    'struckNote': tints.struckNote,
    'linkLine': tints.linkLine,
    'linkGround': tints.linkGround,
    'linkArrowGround': tints.linkArrowGround,
  };
}
