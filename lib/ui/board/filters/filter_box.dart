import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/theme/terminal_corners.dart';
import 'package:terminasks/ui/theme/terminal_metrics.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';
import 'package:terminasks/ui/theme/terminal_typography.dart';

/// The box of a button in the line of the filters: 36 px high, with a border
/// and round corners.
class FilterBox extends StatelessWidget {
  /// Creates the box around [child].
  const FilterBox({
    required this.border,
    required this.padding,
    required this.child,
    this.ground,
    super.key,
  });

  /// How high it is, as the box of the search beside it.
  static const double height = 36;

  /// The room that is left above a line of 20 px in the middle of the box,
  /// inside its border and on a whole pixel.
  static double insetOf(TerminalMetrics metrics) {
    final room =
        metrics.snap(height) - metrics.snap(TerminalTypography.smallLine);
    return metrics.snap(room / 2) - metrics.hairline;
  }

  /// The color of the border.
  final Color border;

  /// The room between the border and [child].
  final EdgeInsets padding;

  /// What is in the box.
  final Widget child;

  /// The color inside the border; null leaves what is behind.
  final Color? ground;

  @override
  Widget build(BuildContext context) {
    final theme = TerminalTheme.of(context);
    final (metrics, motion) = (theme.metrics, theme.motion);
    final corners = BorderRadius.circular(TerminalCorners.panel);
    return AnimatedContainer(
      duration: motion.hover,
      curve: motion.soft,
      height: metrics.snap(height),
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
