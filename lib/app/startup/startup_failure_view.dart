import 'package:flutter/widgets.dart';
import 'package:terminasks/app/startup/startup_result.dart';
import 'package:terminasks/ui/backup/panel/backups_panel_view.dart';
import 'package:terminasks/ui/shell/window_frame.dart';
import 'package:terminasks/ui/startup/startup_failure_screen.dart';

/// The window when the data did not open: the screen that tells it and, over
/// it, the panel of the copies.
class StartupFailureView extends StatefulWidget {
  /// Creates the window of a [failure].
  const StartupFailureView({
    required this.failure,
    required this.isLoading,
    required this.onRetry,
    required this.onClose,
    super.key,
  });

  /// What came out of the load.
  final StartupFailed failure;

  /// Whether the data are loading again. Until that ends, the copies do not
  /// open.
  final bool isLoading;

  /// Loads the data again.
  final VoidCallback onRetry;

  /// Closes the window.
  final VoidCallback onClose;

  @override
  State<StartupFailureView> createState() => _StartupFailureViewState();
}

class _StartupFailureViewState extends State<StartupFailureView> {
  final FocusNode _retryFocus = FocusNode();
  final FocusNode _restoreFocus = FocusNode();
  bool _isPanelOpen = false;

  @override
  void dispose() {
    _retryFocus.dispose();
    _restoreFocus.dispose();
    super.dispose();
  }

  void _retry() {
    // A click does not give it, and this button tells how the load goes.
    _retryFocus.requestFocus();
    widget.onRetry();
  }

  void _openPanel() {
    // The end of the load changes every provider, and would take the panel
    // away from the hands of the person.
    if (!widget.isLoading) {
      setState(() => _isPanelOpen = true);
    }
  }

  void _closePanel() {
    // On its own, the focus would go to who had it before, which may be the
    // button that tries again.
    _restoreFocus.requestFocus();
    setState(() => _isPanelOpen = false);
  }

  @override
  Widget build(BuildContext context) {
    final StartupFailed(:backups, :location, :reason) = widget.failure;
    // The scope keeps the keyboard here after a click outside a button.
    return FocusScope(
      child: WindowFrame(
        body: StartupFailureScreen(
          location: location,
          reason: reason,
          isLoading: widget.isLoading,
          onRetry: _retry,
          onRestore: backups == null ? null : _openPanel,
          onClose: widget.onClose,
          retryFocus: _retryFocus,
          restoreFocus: _restoreFocus,
        ),
        layers: [if (_isPanelOpen) BackupsPanelView(onClose: _closePanel)],
      ),
    );
  }
}
