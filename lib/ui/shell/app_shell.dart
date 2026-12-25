import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/ui/shell/shell_keys.dart';
import 'package:terminasks/ui/shell/window_frame.dart';
import 'package:terminasks/ui/status_bar/status_bar.dart';
import 'package:terminasks/ui/status_bar/status_message.dart';
import 'package:terminasks/ui/status_bar/status_message_provider.dart';

/// The app once its data opened: the frame of the window, the status bar and
/// the keys.
class AppShell extends ConsumerStatefulWidget {
  /// Creates the shell, which tells the [unknownTone] when there is one.
  const AppShell({this.unknownTone, super.key});

  /// What was saved as the tone, when the app does not know it.
  final String? unknownTone;

  @override
  ConsumerState<AppShell> createState() => _AppShellState();
}

class _AppShellState extends ConsumerState<AppShell> {
  @override
  void initState() {
    super.initState();
    if (widget.unknownTone case final unknownTone?) {
      // The screen reader only hears a message that comes after the bar.
      WidgetsBinding.instance.addPostFrameCallback((_) => _tell(unknownTone));
    }
  }

  @override
  Widget build(BuildContext context) {
    return const ShellKeys(
      child: WindowFrame(body: SizedBox.expand(), footer: StatusBar()),
    );
  }

  void _tell(String unknownTone) {
    if (!mounted) {
      return;
    }
    ref
        .read(statusMessageProvider.notifier)
        .show(
          'E187: modo desconhecido: $unknownTone · use claro ou escuro',
          kind: StatusMessageKind.failure,
        );
  }
}
