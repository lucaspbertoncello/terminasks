import 'dart:math';

import 'package:flutter/widgets.dart';
import 'package:terminasks/domain/heatmap/heat_row.dart';
import 'package:terminasks/ui/theme/terminal_metrics.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';

/// A bar in blocks, filled up to a part of its width, which may end in the
/// middle of a block.
class CountBar extends StatelessWidget {
  /// Creates the bar with [sixteenths] sixteenths of it in [color].
  const CountBar({required this.sixteenths, required this.color, super.key});

  /// How high a bar is.
  static const double height = 8;

  /// How much of it is filled, from 0 to [heatBarSteps].
  final int sixteenths;

  /// What the filled part is painted in.
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = TerminalTheme.of(context);
    return CustomPaint(
      painter: _BlocksPainter(
        filled: sixteenths / heatBarSteps,
        ink: color,
        ground: theme.colors.line,
        metrics: theme.metrics,
      ),
    );
  }
}

class _BlocksPainter extends CustomPainter {
  const _BlocksPainter({
    required this.filled,
    required this.ink,
    required this.ground,
    required this.metrics,
  });

  static const double _block = 6;
  static const double _pitch = 8;

  /// From 0 to 1.
  final double filled;
  final Color ink;
  final Color ground;
  final TerminalMetrics metrics;

  @override
  void paint(Canvas canvas, Size size) {
    final end = metrics.snap(size.width * filled);
    for (var at = 0.0; at < size.width; at += _pitch) {
      final left = metrics.snap(at);
      final right = metrics.snap(min(at + _block, size.width));
      final split = end.clamp(left, right);
      canvas
        ..drawRect(
          Rect.fromLTRB(left, 0, split, size.height),
          Paint()..color = ink,
        )
        ..drawRect(
          Rect.fromLTRB(split, 0, right, size.height),
          Paint()..color = ground,
        );
    }
  }

  @override
  bool shouldRepaint(_BlocksPainter oldDelegate) {
    return filled != oldDelegate.filled ||
        ink != oldDelegate.ink ||
        ground != oldDelegate.ground ||
        metrics != oldDelegate.metrics;
  }
}
