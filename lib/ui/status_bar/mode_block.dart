import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/theme/terminal_corners.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';
import 'package:terminasks/ui/theme/terminal_typography.dart';

/// The block at the start of the status bar that names the mode of the keys.
class ModeBlock extends StatelessWidget {
  /// Creates the block.
  const ModeBlock({super.key});

  /// The height of the block: one line of the small text.
  static const double height = TerminalTypography.smallLine;

  static const double _minCharacters = 9;

  // In em. It spaces letters and paints no box, so it is not snapped.
  static const double _letterSpacing = 0.06;

  @override
  Widget build(BuildContext context) {
    final theme = TerminalTheme.of(context);
    final metrics = theme.metrics;
    final small = theme.typography.small;
    final character = metrics.smallCharacter;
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
        color: theme.colors.accent,
        borderRadius: BorderRadius.circular(TerminalCorners.block),
      ),
      child: Center(
        widthFactor: 1,
        child: Text(
          'NORMAL',
          softWrap: false,
          style: small.copyWith(
            color: theme.colors.onAccent,
            fontWeight: FontWeight.w700,
            letterSpacing: _letterSpacing * (small.fontSize ?? 0),
          ),
        ),
      ),
    );
  }
}
