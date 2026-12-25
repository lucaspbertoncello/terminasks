import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/domain/shared/write_failure/write_failure.dart';
import 'package:terminasks/domain/tasks/notice/task_notices.dart';
import 'package:terminasks/ui/board/board_screen.dart';
import 'package:terminasks/ui/board/board_top_bar.dart';
import 'package:terminasks/ui/notice/toast_provider.dart';
import 'package:terminasks/ui/notice/toast_stack_view.dart';
import 'package:terminasks/ui/shared/motion/motion_places.dart';
import 'package:terminasks/ui/shell/app_mode_provider.dart';
import 'package:terminasks/ui/shell/shell_keys.dart';
import 'package:terminasks/ui/shell/window_frame.dart';
import 'package:terminasks/ui/status_bar/failure_notice.dart';
import 'package:terminasks/ui/status_bar/status_bar.dart';
import 'package:terminasks/ui/status_bar/status_message.dart';
import 'package:terminasks/ui/status_bar/status_message_provider.dart';

/// The app once its data opened: the board in the frame of the window, the
/// status bar, the keys and the notices that float over everything.
class AppShell extends ConsumerStatefulWidget {
  /// Creates the shell, which tells once what happened while the data opened.
  const AppShell({
    this.unknownTone,
    this.movedCount = 0,
    this.rolloverFailure,
    super.key,
  });

  /// What was saved as the tone, when the app does not know it.
  final String? unknownTone;

  /// How many tasks the turn of the day took to the late ones.
  final int movedCount;

  /// Why the turn of the day moved no task, when it had some to move.
  final WriteFailure? rolloverFailure;

  @override
  ConsumerState<AppShell> createState() => _AppShellState();
}

class _AppShellState extends ConsumerState<AppShell> {
  @override
  void initState() {
    super.initState();
    // A provider cannot change while the screen is being built.
    WidgetsBinding.instance.addPostFrameCallback((_) => _tellOpening());
  }

  @override
  Widget build(BuildContext context) {
    return const ShellKeys(
      child: MotionPlaces(
        child: Stack(
          fit: StackFit.expand,
          children: [
            WindowFrame(
              titleContent: BoardTopBar(),
              body: BoardScreen(),
              footer: _Footer(),
            ),
            ToastStackView(),
          ],
        ),
      ),
    );
  }

  void _tellOpening() {
    if (!mounted) {
      return;
    }
    final messages = ref.read(statusMessageProvider.notifier);
    if (widget.unknownTone case final unknownTone?) {
      messages.show(
        'E187: modo desconhecido: $unknownTone · use claro ou escuro',
        kind: StatusMessageKind.failure,
      );
    }
    // After the tone, to take its place: the bar holds one message, and the
    // unknown tone is still there to be told the next time.
    if (widget.rolloverFailure case final failure?) {
      messages.showFailure(writeFailureText(failure));
    }
    if (widget.movedCount > 0) {
      ref.read(toastProvider.notifier).show(rolloverNotice(widget.movedCount));
    }
  }
}

/// The status bar, which alone follows the mode.
class _Footer extends ConsumerWidget {
  const _Footer();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return StatusBar(mode: ref.watch(appModeProvider));
  }
}
