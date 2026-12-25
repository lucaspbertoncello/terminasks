import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/theme/mix_colors.dart';
import 'package:terminasks/ui/theme/terminal_colors.dart';
import 'package:terminasks/ui/theme/terminal_metrics.dart';

/// Paints what is behind a day of the agenda, in the hours and in the strips:
/// the ground of the open one, the line on its left and, in the hours, the line
/// at the start of each one.
class AgendaGridPainter extends CustomPainter {
  /// Creates the painter of a day; without [hourHeight], of a day of a strip.
  const AgendaGridPainter({
    required this.colors,
    required this.metrics,
    required this.isOpen,
    this.hourHeight,
  });

  // How much of the ground of the open day is seen.
  static const double _openShare = 0.7;

  /// The colors of the app.
  final TerminalColors colors;

  /// The measures of the screen.
  final TerminalMetrics metrics;

  /// Whether it is the open day.
  final bool isOpen;

  /// The pixels of each hour, or null where there are no hours.
  final int? hourHeight;

  @override
  void paint(Canvas canvas, Size size) {
    if (isOpen) {
      final ground = fadeColor(colors.bg1, _openShare);
      canvas.drawRect(Offset.zero & size, Paint()..color = ground);
    }
    final line = Paint()
      ..color = colors.line
      ..isAntiAlias = false;
    final thickness = metrics.hairline;
    canvas.drawRect(Rect.fromLTWH(0, 0, thickness, size.height), line);
    final step = hourHeight;
    if (step == null) {
      return;
    }
    // Each one is put on a whole pixel by itself: a sum of rounded hours would
    // drift.
    for (var hour = 0; hour * step < size.height; hour++) {
      final top = metrics.snap((hour * step).toDouble());
      canvas.drawRect(
        Rect.fromLTWH(thickness, top, size.width - thickness, thickness),
        line,
      );
    }
  }

  @override
  bool shouldRepaint(AgendaGridPainter oldDelegate) {
    return colors != oldDelegate.colors ||
        metrics != oldDelegate.metrics ||
        isOpen != oldDelegate.isOpen ||
        hourHeight != oldDelegate.hourHeight;
  }
}
