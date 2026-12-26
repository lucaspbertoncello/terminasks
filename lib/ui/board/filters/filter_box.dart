import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/theme/terminal_corners.dart';
import 'package:terminasks/ui/theme/terminal_metrics.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';
import 'package:terminasks/ui/theme/terminal_typography.dart';

/// The box of a button of the filters, with a border and round corners: 36 px
/// high in the line of the board.
class FilterBox extends StatelessWidget {
  /// Creates the box around [child].
  const FilterBox({
    required this.border,
    required this.padding,
    required this.child,
    this.ground,
    this.boxHeight = height,
    this.corner = TerminalCorners.panel,
    super.key,
  });

  /// How high it is in the line of the board, as the box of the search beside
  /// it.
  static const double height = 36;

  /// The room that is left above a line of 20 px in the middle of the box,
  /// inside its border and on a whole pixel.
  static double insetOf(TerminalMetrics metrics, {double boxHeight = height}) {
    return metrics.insetIn(boxHeight, size: TerminalTypography.smallLine);
  }

  /// The color of the border.
  final Color border;

  /// The room between the border and [child].
  final EdgeInsets padding;

  /// What is in the box.
  final Widget child;

  /// The color inside the border; null leaves what is behind.
  final Color? ground;

  /// How high this one is.
  final double boxHeight;

  /// The radius of its corners.
  final double corner;

  @override
  Widget build(BuildContext context) {
    final theme = TerminalTheme.of(context);
    final (metrics, motion) = (theme.metrics, theme.motion);
    final corners = BorderRadius.circular(corner);
    return AnimatedContainer(
      duration: motion.hover,
      curve: motion.soft,
      height: metrics.snap(boxHeight),
      // The container adds the border to this.
      padding: padding,
      decoration: BoxDecoration(
        color: ground,
        border: Border.all(color: border, width: metrics.hairline),
        borderRadius: corners,
      ),
      child: child,
    );
  }
}
