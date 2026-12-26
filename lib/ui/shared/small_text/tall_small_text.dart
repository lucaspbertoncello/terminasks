import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';
import 'package:terminasks/ui/theme/terminal_typography.dart';

/// Small text as today's app sets it on a line of 24: a line of
/// [TerminalTypography.small] with 2 px above it and 2 below.
class TallSmallText extends StatelessWidget {
  /// Puts [child], written in the small size, on its line.
  const TallSmallText({required this.child, super.key});

  /// How high it is with one line.
  static const double height = TerminalTypography.bodyLine;

  static const double _around = (height - TerminalTypography.smallLine) / 2;

  /// The text, in the small style.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final metrics = TerminalTheme.of(context).metrics;
    return Padding(
      padding: EdgeInsets.symmetric(vertical: metrics.snap(_around)),
      child: child,
    );
  }
}
