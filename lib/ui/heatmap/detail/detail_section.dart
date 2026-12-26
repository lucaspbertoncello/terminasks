import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';
import 'package:terminasks/ui/theme/terminal_theme_data.dart';

/// One of the three parts of the summary: its name over what it has.
class DetailSection extends StatelessWidget {
  /// Creates the part called [name], the one at [index].
  const DetailSection({
    required this.index,
    required this.name,
    required this.child,
    super.key,
  });

  static const double _belowName = 6;

  /// Its place among the three.
  final int index;

  /// What it is called.
  final String name;

  /// What it has.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final TerminalThemeData(:colors, :metrics, :typography) = TerminalTheme.of(
      context,
    );
    // Read whole before the one beside it.
    return Semantics(
      container: true,
      explicitChildNodes: true,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            key: ValueKey('heading:$index'),
            container: true,
            header: true,
            label: name,
            excludeSemantics: true,
            child: Text(
              name,
              softWrap: false,
              style: typography.small.copyWith(color: colors.fg3),
            ),
          ),
          SizedBox(height: metrics.snap(_belowName)),
          child,
        ],
      ),
    );
  }
}
