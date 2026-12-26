import 'package:flutter/widgets.dart';
import 'package:terminasks/app/backup/backup_watch.dart';
import 'package:terminasks/app/startup/startup_failure_view.dart';
import 'package:terminasks/app/startup/startup_news.dart';
import 'package:terminasks/app/startup/startup_restore.dart';
import 'package:terminasks/app/startup/startup_result.dart';
import 'package:terminasks/ui/shell/app_shell.dart';
import 'package:terminasks/ui/shell/window_frame.dart';

/// The screen of the result of a load: the app, the empty frame while a copy
/// takes the place of the data, or why the data did not open.
class StartupHome extends StatelessWidget {
  /// Creates the screen of [result].
  const StartupHome({
    required this.result,
    required this.restored,
    required this.isLoading,
    required this.onRetry,
    required this.onClose,
    required this.onVersionTold,
    super.key,
  });

  /// What came out of the load.
  final StartupResult result;

  /// The last copy that was asked to take the place of the data.
  final StartupRestore? restored;

  /// Whether the data are loading again.
  final bool isLoading;

  /// Loads the data again.
  final VoidCallback onRetry;

  /// Closes the window.
  final VoidCallback onClose;

  /// What the app calls once it tells the new version; null when it was
  /// already told.
  final VoidCallback? onVersionTold;

  @override
  Widget build(BuildContext context) {
    return switch (result) {
      final StartupReady opened => BackupWatch(
        child: AppShell(
          unknownTone: opened.unknownTone,
          unknownFont: opened.unknownFont,
          movedCount: opened.movedCount,
          rolloverFailure: opened.rolloverFailure,
          news: startupNews(opened, restored: restored),
          onVersionTold: onVersionTold,
        ),
      ),
      StartupSwapping() => const WindowFrame(body: SizedBox.expand()),
      final StartupFailed failed => StartupFailureView(
        failure: failed,
        isLoading: isLoading,
        onRetry: onRetry,
        onClose: onClose,
      ),
    };
  }
}
