import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/shared/shadow/browser_shadow.dart';
import 'package:terminasks/ui/theme/mix_colors.dart';
import 'package:terminasks/ui/theme/terminal_corners.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';
import 'package:terminasks/ui/theme/terminal_theme_data.dart';

/// The ground of a block or of a chip, with the ring outside it, and the shadow
/// of a block that is being moved. What is on it ends at its edge.
class AgendaItemFrame extends StatelessWidget {
  /// Creates the frame around [child], which fills it.
  const AgendaItemFrame({
    required this.ground,
    required this.child,
    this.isRinged = false,
    this.isMoving = false,
    super.key,
  });

  static const double _ring = 1.5;
  static const double _shadowDown = 16;
  static const double _shadowBlur = 32;
  static const double _shadowSpread = -14;

  /// The color under what the item says.
  final Color ground;

  /// What is on it.
  final Widget child;

  /// Whether the item is selected, or reached by the keyboard.
  final bool isRinged;

  /// Whether it is being moved, over the others.
  final bool isMoving;

  @override
  Widget build(BuildContext context) {
    final TerminalThemeData(:colors, :metrics, :motion) = TerminalTheme.of(
      context,
    );
    final radius = BorderRadius.circular(TerminalCorners.panel);
    return AnimatedContainer(
      duration: motion.blockRing,
      curve: motion.soft,
      decoration: BoxDecoration(
        borderRadius: radius,
        border: Border.all(
          color: isRinged || isMoving
              ? colors.accent
              : fadeColor(colors.accent, 0),
          width: metrics.stroke(_ring),
          strokeAlign: BorderSide.strokeAlignOutside,
        ),
        boxShadow: [
          if (isMoving)
            browserShadow(
              color: colors.shadow,
              down: _shadowDown,
              blur: _shadowBlur,
              spread: _shadowSpread,
            ),
        ],
      ),
      child: AnimatedContainer(
        duration: motion.blockGround,
        curve: motion.soft,
        decoration: BoxDecoration(color: ground, borderRadius: radius),
        child: ClipRRect(borderRadius: radius, child: child),
      ),
    );
  }
}
