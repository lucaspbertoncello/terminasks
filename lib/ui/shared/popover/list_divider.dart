import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/theme/terminal_metrics.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';

/// The line between two groups of a list that opens, with room around it.
class ListDivider extends StatelessWidget {
  /// Creates the line.
  const ListDivider({super.key});

  static const double _room = 4;

  /// How much of the list it takes.
  static double heightIn(TerminalMetrics metrics) {
    return 2 * metrics.snap(_room) + metrics.hairline;
  }

  @override
  Widget build(BuildContext context) {
    final theme = TerminalTheme.of(context);
    return Padding(
      padding: EdgeInsets.symmetric(vertical: theme.metrics.snap(_room)),
      child: SizedBox(
        height: theme.metrics.hairline,
        child: ColoredBox(color: theme.colors.line),
      ),
    );
  }
}
