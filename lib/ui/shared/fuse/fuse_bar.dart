import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:terminasks/domain/tasks/due/fuse.dart';
import 'package:terminasks/ui/shared/blink/blinking.dart';
import 'package:terminasks/ui/theme/mix_colors.dart';
import 'package:terminasks/ui/theme/terminal_metrics.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';

/// The fuse of an extreme task: a line as long as what is left of it, with a
/// spark that blinks at its tip while it burns.
///
/// It takes the width it is given. The spark goes a little beyond the line.
class FuseBar extends StatefulWidget {
  /// Creates the drawing of [fuse].
  const FuseBar({required this.fuse, super.key});

  static const double _thickness = 2;

  /// How much is left, and whether it burns.
  final Fuse fuse;

  @override
  State<FuseBar> createState() => _FuseBarState();
}

class _FuseBarState extends State<FuseBar> {
  final Blinking _blinking = Blinking(steps: _Spark.glow.length);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncBlink();
  }

  @override
  void didUpdateWidget(FuseBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncBlink();
  }

  @override
  void dispose() {
    _blinking.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = TerminalTheme.of(context);
    final metrics = theme.metrics;
    return SizedBox(
      height: metrics.snap(FuseBar._thickness),
      child: CustomSingleChildLayout(
        delegate: _FuseLength(left: widget.fuse.left, metrics: metrics),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned.fill(
              child: ColoredBox(
                key: const ValueKey('fuse'),
                color: theme.colors.hot,
              ),
            ),
            if (widget.fuse.isLit) _Spark(_blinking),
          ],
        ),
      ),
    );
  }

  /// Only a lit fuse blinks.
  void _syncBlink() {
    _blinking.update(
      pace: TerminalTheme.of(context).motion.sparkStep,
      isOn: widget.fuse.isLit,
    );
  }
}

/// The spark, over the end of the line. It is painted apart from everything
/// around it, since it changes many times in a second.
class _Spark extends StatelessWidget {
  const _Spark(this.step);

  /// How much of it is seen at each step, from 0 to 1.
  static const List<double> glow = [1, 0.72, 0.45, 0.72];

  static const double _side = 4;

  // How far it goes past the tip of the line, and above it.
  static const double _beyond = 2;
  static const double _above = 1;

  // The one of [glow] that is on.
  final ValueListenable<int> step;

  @override
  Widget build(BuildContext context) {
    final theme = TerminalTheme.of(context);
    final metrics = theme.metrics;
    return Positioned(
      right: -metrics.snap(_beyond),
      top: -metrics.snap(_above),
      width: metrics.snap(_side),
      height: metrics.snap(_side),
      child: RepaintBoundary(
        child: ValueListenableBuilder(
          valueListenable: step,
          builder: (_, step, _) => ColoredBox(
            key: const ValueKey('spark'),
            color: fadeColor(theme.colors.spark, glow[step]),
          ),
        ),
      ),
    );
  }
}

/// Gives the line the part of the width that is left, in whole pixels.
class _FuseLength extends SingleChildLayoutDelegate {
  const _FuseLength({required this.left, required this.metrics});

  final double left;
  final TerminalMetrics metrics;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) {
    final Size(:width, :height) = constraints.biggest;
    return BoxConstraints.tight(Size(metrics.snap(width * left), height));
  }

  @override
  bool shouldRelayout(_FuseLength oldDelegate) {
    return left != oldDelegate.left || metrics != oldDelegate.metrics;
  }
}
