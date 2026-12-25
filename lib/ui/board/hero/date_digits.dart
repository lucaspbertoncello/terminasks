import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/board/hero/digit_shapes.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';

/// The number of a day drawn large, in cells of the accent.
///
/// It is a drawing, not text: its cells may fall between pixels, as in the SVG
/// of today's app. Whoever uses it says the date to the screen reader.
class DateDigits extends StatelessWidget {
  /// Creates the two digits of [dayOfMonth].
  const DateDigits(this.dayOfMonth, {super.key});

  // In cells: what a digit takes, and where the next one starts.
  static const int _columns = 5;
  static const int _rows = 7;
  static const int _advance = 6;

  /// The day of the month, from 1 to 31.
  final int dayOfMonth;

  @override
  Widget build(BuildContext context) {
    final colors = TerminalTheme.of(context).colors;
    final digits = '$dayOfMonth'.padLeft(2, '0');
    const step = digitCell + digitGap;
    final cells = (digits.length - 1) * _advance + _columns;
    return CustomPaint(
      size: Size(cells * step - digitGap, _rows * step - digitGap),
      painter: _DigitsPainter(digits, colors.accent),
    );
  }
}

class _DigitsPainter extends CustomPainter {
  const _DigitsPainter(this.digits, this.color);

  final String digits;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path();
    for (var place = 0; place < digits.length; place++) {
      _addDigit(path, int.parse(digits[place]), place * DateDigits._advance);
    }
    canvas.drawPath(path, Paint()..color = color);
  }

  /// Adds to [path] the cells of [digit], which starts at [firstColumn].
  void _addDigit(Path path, int digit, int firstColumn) {
    const step = digitCell + digitGap;
    for (final (row, codes) in digitRows[digit].indexed) {
      for (var column = 0; column < codes.length; column++) {
        final origin = Offset((firstColumn + column) * step, row * step);
        final corners = cellCorners(codes[column]);
        if (corners.isNotEmpty) {
          path.addPolygon([for (final at in corners) origin + at], true);
        }
      }
    }
  }

  @override
  bool shouldRepaint(_DigitsPainter oldDelegate) {
    return digits != oldDelegate.digits || color != oldDelegate.color;
  }
}
