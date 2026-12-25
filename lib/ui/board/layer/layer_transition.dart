import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';

/// How a box looks on its way: how much of it is seen, how far below its place
/// it is, and its size.
typedef _Pose = ({double opacity, double below, double scale});

/// Brings a box that opens in the middle of the window up to its place, and
/// takes it down as it leaves, from wherever it is by then.
class LayerTransition extends StatefulWidget {
  /// Moves [child] up as it appears, and down once [isLeaving].
  const LayerTransition({
    required this.isLeaving,
    required this.arrival,
    required this.way,
    required this.child,
    super.key,
  });

  /// Whether the box is on its way out.
  final bool isLeaving;

  /// How long it takes to arrive.
  final Duration arrival;

  /// How far below its place it starts.
  final double way;

  /// The box.
  final Widget child;

  @override
  State<LayerTransition> createState() => _LayerTransitionState();
}

class _LayerTransitionState extends State<LayerTransition>
    with SingleTickerProviderStateMixin {
  static const double _firstScale = 0.985;
  static const _Pose _inPlace = (opacity: 1, below: 0, scale: 1);
  static const _Pose _gone = (opacity: 0, below: 6, scale: 0.99);

  late final AnimationController _controller = AnimationController(vsync: this);
  late _Pose _start = (opacity: 0, below: widget.way, scale: _firstScale);
  _Pose _end = _inPlace;
  Curve _curve = Curves.linear;
  bool _hasStarted = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // The theme is not there before, and also changes later.
    if (!_hasStarted) {
      _hasStarted = true;
      _move(widget.arrival, TerminalTheme.of(context).motion.glide);
    }
  }

  @override
  void didUpdateWidget(LayerTransition oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isLeaving && !oldWidget.isLeaving) {
      final motion = TerminalTheme.of(context).motion;
      _start = _pose;
      _end = _gone;
      _move(motion.dialogOut, motion.leave);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _move(Duration time, Curve curve) {
    _curve = curve;
    _controller
      ..duration = time
      ..forward(from: 0);
  }

  _Pose get _pose {
    final at = _curve.transform(_controller.value);
    double between(double start, double end) => start * (1 - at) + end * at;
    return (
      opacity: between(_start.opacity, _end.opacity),
      below: between(_start.below, _end.below),
      scale: between(_start.scale, _end.scale),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (_, box) {
        final pose = _pose;
        return Opacity(
          opacity: pose.opacity,
          child: Transform.translate(
            offset: Offset(0, pose.below),
            child: Transform.scale(scale: pose.scale, child: box),
          ),
        );
      },
      child: widget.child,
    );
  }
}
