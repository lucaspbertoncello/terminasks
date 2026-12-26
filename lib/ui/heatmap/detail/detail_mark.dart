import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/shared/title/title_measures.dart';
import 'package:terminasks/ui/shared/title/title_strikes.dart';
import 'package:terminasks/ui/theme/terminal_metrics.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';
import 'package:terminasks/ui/theme/terminal_theme_data.dart';
import 'package:terminasks/ui/theme/terminal_typography.dart';

/// The `[x]` of a task that is done, or the `[ ]` of one to do.
///
/// The line across a done title also goes over it, on the same row of pixels,
/// but it is no part of its letters.
class DetailMark extends StatelessWidget {
  /// Creates the mark.
  const DetailMark({required this.isDone, super.key});

  // In characters of the small text.
  static const int _letters = 3;

  /// Whether the task is done.
  final bool isDone;

  @override
  Widget build(BuildContext context) {
    final TerminalThemeData(:colors, :metrics, :typography) = TerminalTheme.of(
      context,
    );
    final text = isDone ? '[x]' : '[ ]';
    final style = typography.small.copyWith(
      color: isDone ? colors.green : colors.fg3,
    );
    return SizedBox(
      width: metrics.snap(_letters * metrics.smallCharacter),
      child: CustomPaint(
        foregroundPainter: isDone
            ? _StrikePainter(
                text: text,
                style: style,
                color: colors.fg3,
                scaler: MediaQuery.textScalerOf(context),
                metrics: metrics,
              )
            : null,
        child: Text(
          text,
          softWrap: false,
          overflow: TextOverflow.visible,
          style: style,
        ),
      ),
    );
  }
}

/// The line of a title, as long as the box.
class _StrikePainter extends CustomPainter {
  const _StrikePainter({
    required this.text,
    required this.style,
    required this.color,
    required this.scaler,
    required this.metrics,
  });

  final String text;
  final TextStyle style;
  final Color color;
  final TextScaler scaler;
  final TerminalMetrics metrics;

  @override
  void paint(Canvas canvas, Size size) {
    // Measured and placed as the one of the title beside it.
    final painter = TextPainter(textDirection: TextDirection.ltr);
    writeTitle(painter, text, style: style, scaler: scaler);
    painter.layout();
    final strikes = titleStrikes(
      painter,
      size: scaler.scale(TerminalTypography.smallSize),
      ascent: measureTitle(text, style: style, scaler: scaler).ascent,
      metrics: metrics,
    );
    painter.dispose();
    for (final strike in strikes) {
      canvas.drawRect(
        Rect.fromLTWH(0, strike.top, size.width, strike.height),
        Paint()..color = color,
      );
    }
  }

  @override
  bool shouldRepaint(_StrikePainter oldDelegate) {
    return text != oldDelegate.text ||
        style != oldDelegate.style ||
        color != oldDelegate.color ||
        scaler != oldDelegate.scaler ||
        metrics != oldDelegate.metrics;
  }
}
