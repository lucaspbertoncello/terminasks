import 'package:flutter/widgets.dart';
import 'package:terminasks/domain/command/command_hints.dart';
import 'package:terminasks/ui/board/command/command_hint_row.dart';
import 'package:terminasks/ui/shared/floating/popover_box.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';

/// The box with what the command line suggests, or nothing when it suggests
/// nothing. It is only read: a press on it does nothing.
class CommandHintsBox extends StatelessWidget {
  /// Creates the box of [hints], as wide as it can be in its room.
  const CommandHintsBox({required this.hints, super.key});

  static const double _width = 620;

  // Above the first line and below the last one.
  static const double _padding = 6;

  /// What is suggested, in order.
  final List<CommandHint> hints;

  @override
  Widget build(BuildContext context) {
    if (hints.isEmpty) {
      return const SizedBox.shrink();
    }
    final theme = TerminalTheme.of(context);
    final metrics = theme.metrics;
    return Container(
      key: const ValueKey('hints'),
      width: metrics.snap(_width),
      padding: EdgeInsets.symmetric(vertical: metrics.snap(_padding)),
      decoration: popoverBox(theme),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (index, hint) in hints.indexed)
            CommandHintRow(hint, key: ValueKey('row:$index')),
        ],
      ),
    );
  }
}
