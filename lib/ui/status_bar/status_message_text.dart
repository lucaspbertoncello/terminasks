import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/status_bar/status_message.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';

/// The message of the status bar, on one line. Who shows the message is who
/// tells it to the screen reader.
class StatusMessageText extends StatelessWidget {
  /// Creates the line of [message], which is empty when that is null.
  const StatusMessageText(this.message, {super.key});

  /// What is said, or null when there is nothing to say.
  final StatusMessage? message;

  @override
  Widget build(BuildContext context) {
    final theme = TerminalTheme.of(context);
    final colors = theme.colors;
    final message = this.message;
    if (message == null) {
      return const SizedBox.shrink();
    }
    return Text(
      message.text,
      key: const ValueKey('message'),
      maxLines: 1,
      softWrap: false,
      overflow: TextOverflow.ellipsis,
      style: theme.typography.small.copyWith(
        color: switch (message.kind) {
          StatusMessageKind.info => colors.fg,
          StatusMessageKind.success => colors.green,
          StatusMessageKind.failure => colors.red,
        },
      ),
    );
  }
}
