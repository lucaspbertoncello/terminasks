import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';

/// A border of dashes around [child], as a browser draws it. It paints nothing
/// inside.
///
/// Without a child, whoever uses it gives it an exact size, and it goes around
/// that.
class DashedFrame extends StatelessWidget {
  /// Creates the border of [color], with corners of [radius].
  const DashedFrame({
    required this.color,
    required this.radius,
    this.child,
    super.key,
  });

  /// The color of the dashes.
  final Color color;

  /// The radius of the corners, on the outer side of the border.
  final double radius;

  /// What stays inside the border.
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final line = TerminalTheme.of(context).metrics.hairline;
    return CustomPaint(
      painter: _DashesPainter(color: color, radius: radius, line: line),
      child: Padding(padding: EdgeInsets.all(line), child: child),
    );
  }
}

class _DashesPainter extends CustomPainter {
  const _DashesPainter({
    required this.color,
    required this.radius,
    required this.line,
  });

  // How long a dash and the gap after it are, for each pixel of thickness.
  static const double _dash = 3;
  static const double _gap = 2;

  final Color color;
  final double radius;

  /// How thick the border is.
  final double line;

  @override
  void paint(Canvas canvas, Size size) {
    final border = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(radius),
    );
    final turn = Path()..addRRect(border.deflate(line / 2));
    final dashes = Path();
    for (final metric in turn.computeMetrics()) {
      // The gaps give or take what makes the last one end where the first dash
      // starts.
      final count = (metric.length / (line * (_dash + _gap))).round();
      for (var index = 0; index < count; index++) {
        final start = metric.length * index / count;
        dashes.addPath(
          metric.extractPath(start, start + line * _dash),
          Offset.zero,
        );
      }
    }
    canvas.drawPath(
      dashes,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = line,
    );
  }

  @override
  bool shouldRepaint(_DashesPainter oldDelegate) {
    return color != oldDelegate.color ||
        radius != oldDelegate.radius ||
        line != oldDelegate.line;
  }
}
