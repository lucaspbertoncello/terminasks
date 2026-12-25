import 'package:flutter/semantics.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/ui/status_bar/status_message.dart';
import 'package:terminasks/ui/status_bar/status_message_provider.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';

/// The message of the status bar, on one line, told to the screen reader as it
/// arrives.
class StatusMessageText extends ConsumerWidget {
  /// Creates the line, which is empty while there is no message.
  const StatusMessageText({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = TerminalTheme.of(context);
    final colors = theme.colors;
    // A live region says nothing on the desktop: the message is announced.
    ref.listen(statusMessageProvider, (_, message) {
      if (message != null) {
        SemanticsService.sendAnnouncement(
          View.of(context),
          message.text,
          Directionality.of(context),
        );
      }
    });
    final message = ref.watch(statusMessageProvider);
    if (message == null) {
      return const SizedBox.shrink();
    }
    return Text(
      message.text,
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
