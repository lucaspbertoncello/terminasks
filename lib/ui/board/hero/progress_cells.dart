import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:terminasks/domain/calendar/spoken_day.dart';
import 'package:terminasks/domain/tasks/day_progress.dart';
import 'package:terminasks/ui/theme/terminal_metrics.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';
import 'package:terminasks/ui/theme/terminal_theme_data.dart';

/// The progress of a day drawn in cells: the done ones, then the ones under
/// way, then the rest.
class ProgressCells extends StatelessWidget {
  /// Creates the bar of [progress].
  const ProgressCells({required this.progress, super.key});

  static const double _width = 144;
  static const double _height = 10;

  /// How far the day is.
  final DayProgress progress;

  @override
  Widget build(BuildContext context) {
    final TerminalThemeData(:colors, :tints, :metrics) = TerminalTheme.of(
      context,
    );
    return Semantics(
      container: true,
      label: progressLabel(progress),
      child: CustomPaint(
        size: Size(metrics.snap(_width), metrics.snap(_height)),
        painter: _CellsPainter(
          colors: [
            for (var cell = 0; cell < progressBarCells; cell++)
              if (cell < progress.doneCells)
                colors.green
              else if (cell < progress.reachedCells)
                tints.doingCells
              else
                colors.line2,
          ],
          metrics: metrics,
        ),
      ),
    );
  }
}

class _CellsPainter extends CustomPainter {
  const _CellsPainter({required this.colors, required this.metrics});

  static const double _cell = 6;
  static const double _pitch = 8;

  /// The color of each cell.
  final List<Color> colors;
  final TerminalMetrics metrics;

  @override
  void paint(Canvas canvas, Size size) {
    for (final (index, color) in colors.indexed) {
      final left = index * _pitch;
      canvas.drawRect(
        Rect.fromLTRB(
          metrics.snap(left),
          0,
          metrics.snap(left + _cell),
          size.height,
        ),
        Paint()..color = color,
      );
    }
  }

  @override
  bool shouldRepaint(_CellsPainter oldDelegate) {
    return metrics != oldDelegate.metrics ||
        !listEquals(colors, oldDelegate.colors);
  }
}
