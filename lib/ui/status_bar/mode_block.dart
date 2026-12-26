import 'dart:math';

import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/shared/whole_width/whole_width.dart';
import 'package:terminasks/ui/status_bar/app_mode.dart';
import 'package:terminasks/ui/theme/terminal_corners.dart';
import 'package:terminasks/ui/theme/terminal_metrics.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';
import 'package:terminasks/ui/theme/terminal_typography.dart';

/// The block at the start of the status bar that names the mode of the keys.
class ModeBlock extends StatelessWidget {
  /// Creates the block of [mode].
  const ModeBlock(this.mode, {super.key});

  /// The mode that is named.
  final AppMode mode;

  /// The height of the block: one line of the small text.
  static const double height = TerminalTypography.smallLine;

  static const double _minCharacters = 9;

  // In em. It spaces letters and paints no box, so it is not snapped.
  static const double _letterSpacing = 0.06;

  /// How wide the block of [mode] is, before it is fitted to the pixels of the
  /// screen.
  static double widthOf(TerminalMetrics metrics, AppMode mode) {
    final character = metrics.smallCharacter;
    final letter = character + _letterSpacing * TerminalTypography.smallSize;
    return max(
      _minCharacters * character,
      mode.label.length * letter + 2 * character,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = TerminalTheme.of(context);
    final metrics = theme.metrics;
    final small = theme.typography.small;
    final character = metrics.smallCharacter;
    final colors = theme.colors;
    final ground = switch (mode) {
      AppMode.normal => colors.accent,
      AppMode.insert => colors.green,
      AppMode.help => colors.yellow,
      AppMode.move => colors.orange,
      AppMode.command => colors.violet,
    };
    return AnimatedContainer(
      key: const ValueKey('mode'),
      duration: theme.motion.modeGround,
      curve: theme.motion.soft,
      height: metrics.snap(height),
      constraints: BoxConstraints(
        minWidth: metrics.snap(_minCharacters * character),
      ),
      padding: EdgeInsets.symmetric(horizontal: metrics.snap(character)),
      decoration: BoxDecoration(
        color: ground,
        borderRadius: BorderRadius.circular(TerminalCorners.block),
      ),
      // A word wider than the least width still ends on a whole pixel.
      child: WholeWidth(
        child: Center(
          widthFactor: 1,
          child: Text(
            mode.label,
            softWrap: false,
            style: small.copyWith(
              color: colors.onAccent,
              fontWeight: FontWeight.w700,
              letterSpacing: _letterSpacing * TerminalTypography.smallSize,
            ),
          ),
        ),
      ),
    );
  }
}
