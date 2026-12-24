import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';

/// The `t` made of cells and the cursor after it.
class BrandMark extends StatelessWidget {
  /// Creates the mark.
  const BrandMark({super.key});

  /// The size of the mark, before it is fitted to the pixels of the screen.
  static const Size size = Size(23, 20);

  @override
  Widget build(BuildContext context) {
    final theme = TerminalTheme.of(context);
    return CustomPaint(
      size: Size(
        theme.metrics.snap(size.width),
        theme.metrics.snap(size.height),
      ),
      painter: _BrandMarkPainter(
        letter: theme.colors.accent,
        cursor: theme.colors.fg,
      ),
    );
  }
}

/// Draws the mark as the vector it is: only its frame falls on whole pixels.
class _BrandMarkPainter extends CustomPainter {
  const _BrandMarkPainter({required this.letter, required this.cursor});

  // The cells and the cursor below are measured in a frame of this height.
  static const double _frameHeight = 68;
  static const Size _cell = Size(8, 8);
  static const Radius _corner = Radius.circular(1);
  static const Rect _cursor = Rect.fromLTWH(58, 0, 20, 68);
  static const List<Offset> _cells = [
    Offset(10, 0),
    Offset(10, 10),
    Offset(0, 20),
    Offset(10, 20),
    Offset(20, 20),
    Offset(30, 20),
    Offset(10, 30),
    Offset(10, 40),
    Offset(10, 50),
    Offset(40, 50),
    Offset(20, 60),
    Offset(30, 60),
  ];

  final Color letter;
  final Color cursor;

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..save()
      ..scale(size.height / _frameHeight);
    final letterPaint = Paint()..color = letter;
    for (final cell in _cells) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(cell & _cell, _corner),
        letterPaint,
      );
    }
    canvas
      ..drawRRect(
        RRect.fromRectAndRadius(_cursor, _corner),
        Paint()..color = cursor,
      )
      ..restore();
  }

  @override
  bool shouldRepaint(_BrandMarkPainter oldDelegate) {
    return letter != oldDelegate.letter || cursor != oldDelegate.cursor;
  }
}
