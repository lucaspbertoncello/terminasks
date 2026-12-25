import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/shared/button/terminal_button.dart';
import 'package:terminasks/ui/theme/terminal_metrics.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';

/// Tells that the data did not open, why, and that nothing was lost.
///
/// It is only the middle of the window: who shows it paints the ground.
class StartupFailureScreen extends StatelessWidget {
  /// Creates the screen for a failure.
  const StartupFailureScreen({
    required this.location,
    required this.reason,
    required this.onRetry,
    required this.onClose,
    super.key,
  });

  static const double _gap = 16;
  static const int _reasonLines = 6;
  static const String _untouched = 'nada foi apagado nem gravado por cima.';

  /// Where the database is, or null when not even the path was found.
  final String? location;

  /// Why the data did not open.
  final String reason;

  /// Loads the data again.
  final VoidCallback onRetry;

  /// Closes the window.
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final theme = TerminalTheme.of(context);
    final colors = theme.colors;
    final typography = theme.typography;
    final metrics = theme.metrics;
    final gap = SizedBox(height: metrics.snap(_gap));
    final text = typography.body.copyWith(color: colors.fg2);
    return CustomSingleChildLayout(
      delegate: _MiddleBlock(metrics),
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
            children: [
              TerminalButton(
                label: 'tentar de novo',
                onPressed: onRetry,
                hasInitialFocus: true,
              ),
              SizedBox(width: metrics.snap(metrics.bodyCharacter)),
              TerminalButton(label: 'fechar', onPressed: onClose),
            ],
          ),
        ],
      ),
    );
  }
}

/// Puts a block in the middle of the window, on whole pixels.
class _MiddleBlock extends SingleChildLayoutDelegate {
  const _MiddleBlock(this._metrics);

  static const double _maxWidth = 640;

  final TerminalMetrics _metrics;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) {
    return constraints.loosen().enforce(
      BoxConstraints(maxWidth: _metrics.snap(_maxWidth)),
    );
  }

  @override
  Offset getPositionForChild(Size size, Size childSize) {
    return Offset(
      _metrics.snap((size.width - childSize.width) / 2),
      _metrics.snap((size.height - childSize.height) / 2),
    );
  }

  @override
  bool shouldRelayout(_MiddleBlock oldDelegate) {
    return _metrics != oldDelegate._metrics;
  }
}
