import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';

/// Two sides of a small square, which point down when a folder is open and to
/// the right when it is shut, and turn from one to the other.
class FolderCaret extends StatelessWidget {
  /// Creates the arrow of a folder that [isShut] or not.
  const FolderCaret({required this.isShut, super.key});

  /// The side of the square before it turns.
  static const double side = 6;

  static const double _line = 1.5;

  // In turns: 45 degrees to each side.
  static const double _down = 0.125;

  /// Whether the folder hides its notes.
  final bool isShut;

  @override
  Widget build(BuildContext context) {
    final theme = TerminalTheme.of(context);
    final metrics = theme.metrics;
    return AnimatedRotation(
      turns: isShut ? -_down : _down,
      duration: theme.motion.expandArrow,
      curve: theme.motion.glide,
      child: SizedBox.square(
        key: const ValueKey('caret'),
        dimension: metrics.snap(side),
        child: CustomPaint(
          painter: _Corner(theme.colors.fg3, metrics.stroke(_line)),
        ),
      ),
    );
  }
}

/// The right side and the lower side of a square, [line] thick.
class _Corner extends CustomPainter {
  const _Corner(this.color, this.line);

  final Color color;
  final double line;

  @override
  void paint(Canvas canvas, Size size) {
    final Size(:width, :height) = size;
    // One shape, so that the corner is as dark as the sides.
    canvas.drawPath(
      Path()..addPolygon([
        Offset(width - line, 0),
        Offset(width, 0),
        Offset(width, height),
        Offset(0, height),
        Offset(0, height - line),
        Offset(width - line, height - line),
      ], true),
      Paint()..color = color,
    );
  }

  @override
  bool shouldRepaint(_Corner oldDelegate) {
    return color != oldDelegate.color || line != oldDelegate.line;
  }
}
