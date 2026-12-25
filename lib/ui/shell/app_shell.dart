import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/ui/notice/toast_stack_view.dart';
import 'package:terminasks/ui/shell/shell_keys.dart';
import 'package:terminasks/ui/shell/window_frame.dart';
import 'package:terminasks/ui/status_bar/status_bar.dart';
import 'package:terminasks/ui/status_bar/status_message.dart';
import 'package:terminasks/ui/status_bar/status_message_provider.dart';

/// The app once its data opened: the frame of the window, the status bar, the
/// keys and the notices that float over everything.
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
      // A provider cannot change while the screen is being built.
      WidgetsBinding.instance.addPostFrameCallback((_) => _tell(unknownTone));
    }
  }

  @override
  Widget build(BuildContext context) {
    return const ShellKeys(
      child: Stack(
        fit: StackFit.expand,
        children: [
          WindowFrame(body: SizedBox.expand(), footer: StatusBar()),
          ToastStackView(),
        ],
      ),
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
