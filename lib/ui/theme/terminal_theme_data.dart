import 'package:flutter/foundation.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';
import 'package:terminasks/ui/theme/terminal_colors.dart';
import 'package:terminasks/ui/theme/terminal_metrics.dart';
import 'package:terminasks/ui/theme/terminal_motion.dart';
import 'package:terminasks/ui/theme/terminal_tints.dart';
import 'package:terminasks/ui/theme/terminal_typography.dart';

/// Everything a component needs to draw itself.
///
/// Two themes are equal when they were made from the same three inputs.
@immutable
final class TerminalThemeData {
  /// Creates the theme for a [tone], a screen with [pixelRatio] physical pixels
  /// in each logical one, and the choice of the person about motion.
  factory TerminalThemeData({
    required Tone tone,
    required double pixelRatio,
    required bool isMotionReduced,
  }) {
    const typography = TerminalTypography();
    return TerminalThemeData._(
      tone: tone,
      pixelRatio: pixelRatio,
      isMotionReduced: isMotionReduced,
      typography: typography,
      metrics: TerminalMetrics(pixelRatio: pixelRatio, typography: typography),
    );
  }

  TerminalThemeData._({
    required this.tone,
    required this._pixelRatio,
    required this._isMotionReduced,
    required this.typography,
    required this.metrics,
  }) : colors = clayPalette(tone),
       tints = TerminalTints(clayPalette(tone), tone),
       motion = TerminalMotion(isReduced: _isMotionReduced);

  final double _pixelRatio;
  final bool _isMotionReduced;

  /// Whether the theme is dark or light.
  final Tone tone;

  /// The colors of [tone].
  final TerminalColors colors;

  /// The colors made from [colors].
  final TerminalTints tints;

  /// The styles of text.
  final TerminalTypography typography;

  /// The measures in whole pixels and in characters.
  final TerminalMetrics metrics;

  /// The durations and the curves.
  final TerminalMotion motion;

  @override
  bool operator ==(Object other) {
    return other is TerminalThemeData &&
        other.tone == tone &&
        other._pixelRatio == _pixelRatio &&
        other._isMotionReduced == _isMotionReduced;
  }

  @override
  int get hashCode => Object.hash(tone, _pixelRatio, _isMotionReduced);
}
