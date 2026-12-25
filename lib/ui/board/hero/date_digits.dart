import 'dart:ui';

import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/board/hero/digit_shapes.dart';
import 'package:terminasks/ui/theme/terminal_motion.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';
import 'package:terminasks/ui/theme/terminal_theme_data.dart';

/// The number of a day drawn large, in cells of the accent, which grow one
/// after the other when it comes in.
///
/// It is a drawing, not text: its cells may fall between pixels, as in the SVG
/// of today's app. Whoever uses it says the date to the screen reader.
class DateDigits extends StatelessWidget {
  /// Creates the two digits of [dayOfMonth].
  const DateDigits(
    this.dayOfMonth, {
    this.way = kAlwaysCompleteAnimation,
    super.key,
  });

  // In cells: what a digit takes, and where the next one starts.
  static const int _columns = 5;
  static const int _rows = 7;
  static const int _advance = 6;

  // How many turns later than the first one a digit comes in, and the last cell
  // of the number.
  static const int _digitTurns = 4;
  static const int _lastTurn = _columns - 1 + _rows - 1 + _digitTurns;

  // How large a cell comes in.
  static const double _firstScale = 0.2;

  /// The day of the month, from 1 to 31.
  final int dayOfMonth;

  /// How much of the time of [entranceOf] is gone, from 0 to 1.
  final Animation<double> way;

  /// How long all of the cells take to come in.
  static Duration entranceOf(TerminalMotion motion) {
    return motion.digitIn + motion.digitInStep * _lastTurn;
  }

  @override
  Widget build(BuildContext context) {
    final TerminalThemeData(:colors, :motion) = TerminalTheme.of(context);
    final digits = '$dayOfMonth'.padLeft(2, '0');
    const step = digitCell + digitGap;
    final cells = (digits.length - 1) * _advance + _columns;
    return CustomPaint(
      size: Size(cells * step - digitGap, _rows * step - digitGap),
      painter: _DigitsPainter(digits, colors.accent, motion, way),
    );
  }
}

/// A cell of the number: its corners in it, and in which turn it comes in.
typedef _Cell = ({List<Offset> corners, Offset center, int turn});

class _DigitsPainter extends CustomPainter {
  _DigitsPainter(this.digits, this.color, this.motion, this.way)
    : super(repaint: way);

  final String digits;
  final Color color;
  final TerminalMotion motion;
  final Animation<double> way;

  late final List<_Cell> _cells = [
    for (var place = 0; place < digits.length; place++)
      ..._cellsOf(int.parse(digits[place]), place),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    if (way.value == 1) {
      final path = Path();
      for (final (:corners, center: _, turn: _) in _cells) {
        path.addPolygon(corners, true);
      }
      canvas.drawPath(path, Paint()..color = color);
      return;
    }
    final gone = DateDigits.entranceOf(motion) * way.value;
    for (final cell in _cells) {
      final time = gone - motion.digitInStep * cell.turn;
      if (time > Duration.zero) {
        _paintGrowing(canvas, cell, time);
      }
    }
  }

  /// Paints [cell] when [time] of its entrance is gone.
  void _paintGrowing(Canvas canvas, _Cell cell, Duration time) {
    final part = time.inMicroseconds / motion.digitIn.inMicroseconds;
    final seen = motion.glide.transform(clampDouble(part, 0, 1));
    const first = DateDigits._firstScale;
    final scale = first + (1 - first) * seen;
    final (:corners, :center, turn: _) = cell;
    final path = Path()
      ..addPolygon([
        for (final corner in corners) center + (corner - center) * scale,
      ], true);
    canvas.drawPath(
      path,
      Paint()..color = color.withValues(alpha: color.a * seen),
    );
  }

  /// The cells of [digit], which is the one in [place], from the left.
  static List<_Cell> _cellsOf(int digit, int place) {
    const step = digitCell + digitGap;
    const middle = Offset(digitCell / 2, digitCell / 2);
    final cells = <_Cell>[];
    for (final (row, codes) in digitRows[digit].indexed) {
      for (var column = 0; column < codes.length; column++) {
        final x = (place * DateDigits._advance + column) * step;
        final origin = Offset(x, row * step);
        final corners = cellCorners(codes[column]);
        if (corners.isNotEmpty) {
          cells.add((
            corners: [for (final at in corners) origin + at],
            center: origin + middle,
            turn: column + row + place * DateDigits._digitTurns,
          ));
        }
      }
    }
    return cells;
  }

  @override
  bool shouldRepaint(_DigitsPainter oldDelegate) {
    return digits != oldDelegate.digits ||
        color != oldDelegate.color ||
        way != oldDelegate.way;
  }
}
