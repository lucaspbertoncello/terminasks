import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/shared/button/terminal_button.dart';
import 'package:terminasks/ui/shared/whole_center/whole_center.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';

/// Tells that the data did not open, why, and that nothing was lost.
///
/// It is only the middle of the window: who shows it paints the ground.
class StartupFailureScreen extends StatelessWidget {
  /// Creates the screen for a failure.
  const StartupFailureScreen({
    required this.location,
    required this.reason,
    required this.isLoading,
    required this.onRetry,
    required this.onRestore,
    required this.onClose,
    this.retryFocus,
    this.restoreFocus,
    super.key,
  });

  static const double _maxWidth = 640;
  static const double _gap = 16;
  static const int _reasonLines = 6;
  static const String _untouched = 'nada foi apagado nem gravado por cima.';

  /// Where the database is, or null when not even the path was found.
  final String? location;

  /// Why the data did not open.
  final String reason;

  /// Whether the data are loading again, which the button of [onRetry] says.
  final bool isLoading;

  /// Loads the data again. While they load, it is still called and has nothing
  /// to do: the button cannot be disabled without losing the focus.
  final VoidCallback onRetry;

  /// Shows the copies of the data. Null when nobody knows where they are: then
  /// there is no button for it.
  final VoidCallback? onRestore;

  /// Closes the window.
  final VoidCallback onClose;

  /// The focus of the button of [onRetry], when who uses it needs to give it.
  final FocusNode? retryFocus;

  /// The focus of the button of [onRestore], when who uses it needs to give it.
  final FocusNode? restoreFocus;

  @override
  Widget build(BuildContext context) {
    final theme = TerminalTheme.of(context);
    final colors = theme.colors;
    final typography = theme.typography;
    final metrics = theme.metrics;
    final gap = SizedBox(height: metrics.snap(_gap));
    final text = typography.body.copyWith(color: colors.fg2);
    return WholeCenter(
      limits: BoxConstraints(maxWidth: metrics.snap(_maxWidth)),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'não consegui abrir os seus dados',
            style: typography.title.copyWith(color: colors.fg),
          ),
          gap,
          if (location case final location?) ...[
            Text('$_untouched o arquivo está em:', style: text),
            Text(location, style: text.copyWith(color: colors.fg)),
          ] else
            Text(_untouched, style: text),
          gap,
          Text(
            reason,
            maxLines: _reasonLines,
            overflow: TextOverflow.ellipsis,
            style: typography.small.copyWith(color: colors.fg3),
          ),
          gap,
          Row(
            mainAxisSize: MainAxisSize.min,
            spacing: metrics.snap(metrics.bodyCharacter),
            children: [
              TerminalButton(
                label: isLoading ? 'tentando abrir…' : 'tentar de novo',
                onPressed: onRetry,
                focusNode: retryFocus,
                hasInitialFocus: true,
              ),
              if (onRestore case final onRestore?)
                TerminalButton(
                  label: 'restaurar uma cópia',
                  onPressed: onRestore,
                  focusNode: restoreFocus,
                ),
              TerminalButton(label: 'fechar', onPressed: onClose),
            ],
          ),
        ],
      ),
    );
  }
}
