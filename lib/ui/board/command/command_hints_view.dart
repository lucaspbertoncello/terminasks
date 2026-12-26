import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/domain/command/command_hints.dart';
import 'package:terminasks/ui/board/command/command_hints_box.dart';
import 'package:terminasks/ui/board/command/command_text_provider.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';

/// What the open command line suggests for what is written in it, over the left
/// foot of the board. It fills the window, and lets through every press that is
/// not on its box.
class CommandHintsView extends ConsumerWidget {
  /// Creates the suggestions.
  const CommandHintsView({super.key});

  // The margin of the board, which is also the least at the right.
  static const double _side = 16;

  // From the foot of the window.
  static const double _foot = 42;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = TerminalTheme.of(context);
    final side = theme.metrics.snap(_side);
    return Padding(
      padding: EdgeInsets.only(
        left: side,
        right: side,
        bottom: theme.metrics.snap(_foot),
      ),
      child: Align(
        alignment: Alignment.bottomLeft,
        child: CommandHintsBox(
          hints: commandHints(
            ref.watch(commandTextProvider),
            tone: theme.tone,
            font: theme.font,
          ),
        ),
      ),
    );
  }
}
