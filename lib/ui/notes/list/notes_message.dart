import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';

/// What is said in place of the list, when it has nothing to show.
class NotesMessage extends StatelessWidget {
  /// Creates the words [parts], one after the other.
  const NotesMessage(this.parts, {super.key});

  static const double _above = 28;
  static const double _side = 10;

  /// What it says.
  final List<InlineSpan> parts;

  @override
  Widget build(BuildContext context) {
    final theme = TerminalTheme.of(context);
    final metrics = theme.metrics;
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: metrics.snap(_side),
        vertical: metrics.snap(_above),
      ),
      child: Text.rich(
        key: const ValueKey('empty'),
        TextSpan(children: parts),
        style: theme.typography.body.copyWith(color: theme.colors.fg3),
      ),
    );
  }
}
