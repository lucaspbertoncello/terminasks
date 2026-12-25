import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';
import 'package:terminasks/ui/theme/terminal_theme_data.dart';

/// The box of a field: ground, border and, with [isFocused], the accent border
/// and the ring around it.
class FieldBox extends StatelessWidget {
  /// Creates the box around [child].
  const FieldBox({
    required this.isFocused,
    required this.height,
    required this.padding,
    required this.radius,
    required this.borderColor,
    required this.child,
    this.isHovered = false,
    super.key,
  });

  static const double _ringWidth = 3;

  /// Whether the border and the ring show that the focus is here.
  final bool isFocused;

  /// Whether the mouse is on a box that is pressed.
  final bool isHovered;

  /// How high the box is; the ring takes no room.
  final double height;

  /// What stays between the border and [child].
  final EdgeInsetsGeometry padding;

  /// The radius of the corners.
  final double radius;

  /// The color of the border at rest.
  final Color borderColor;

  /// What the box holds.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final TerminalThemeData(:colors, :tints, :metrics, :motion) =
        TerminalTheme.of(context);
    // Clear and not absent, so that it fades in and out.
    final ring = isFocused
        ? tints.focusRing
        : tints.focusRing.withValues(alpha: 0);
    final corners = BorderRadius.circular(radius);
    final atRest = isHovered ? colors.fg3 : borderColor;
    return AnimatedContainer(
      duration: motion.hover,
      curve: motion.soft,
      height: metrics.snap(height),
      padding: padding,
      decoration: BoxDecoration(
        color: colors.bg,
        border: Border.all(
          color: isFocused ? colors.accent : atRest,
          width: metrics.hairline,
        ),
        borderRadius: corners,
      ),
      // Drawn outside as a border: a shadow would tint what is inside.
      foregroundDecoration: BoxDecoration(
        border: Border.all(
          color: ring,
          width: metrics.stroke(_ringWidth),
          strokeAlign: BorderSide.strokeAlignOutside,
        ),
        borderRadius: corners,
      ),
      child: child,
    );
  }
}
