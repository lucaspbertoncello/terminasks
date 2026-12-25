import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/board/motion/day_move.dart';
import 'package:terminasks/ui/shared/motion/curve_after.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';

/// Moves a card sideways when another day opens: the new cards come from the
/// side of their day, and the ones of before go to the other one.
class DayChangeMotion extends StatefulWidget {
  /// Creates the movement of [child].
  const DayChangeMotion({
    required this.move,
    required this.isSettled,
    required this.child,
    super.key,
  });

  // How far they come from, and how far they go.
  static const double _wayIn = 22;
  static const double _wayOut = 16;

  /// What to do; another one begins from the start. Null lets the last one end.
  final DayMove? move;

  /// Whether a card with nothing to do is in its place at once.
  final bool isSettled;

  /// The card.
  final Widget child;

  @override
  State<DayChangeMotion> createState() => _DayChangeMotionState();
}

/// How far to the right of its place a card is seen, and how much of it.
typedef _Pose = ({double aside, double opacity});

class _DayChangeMotionState extends State<DayChangeMotion>
    with SingleTickerProviderStateMixin {
  static const _Pose _rest = (aside: 0, opacity: 1);

  late final AnimationController _clock = AnimationController(
    vsync: this,
    value: 1,
  );

  // Where the movement goes from and to, and how.
  _Pose _first = _rest;
  _Pose _last = _rest;
  Curve _curve = Curves.linear;

  // The last one that began.
  DayMove? _move;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _follow();
  }

  @override
  void didUpdateWidget(DayChangeMotion oldWidget) {
    super.didUpdateWidget(oldWidget);
    _follow();
  }

  @override
  void dispose() {
    _clock.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MatrixTransition(
      animation: _clock,
      onTransform: (_) => Matrix4.translationValues(_seen.aside, 0, 0),
      child: FadeTransition(
        opacity: _clock.drive(
          Animatable<double>.fromCallback((_) => _seen.opacity),
        ),
        child: widget.child,
      ),
    );
  }

  _Pose get _seen {
    final way = _curve.transform(_clock.value);
    return (
      aside: _first.aside + (_last.aside - _first.aside) * way,
      opacity: _first.opacity + (_last.opacity - _first.opacity) * way,
    );
  }

  void _follow() {
    final move = widget.move;
    if (move != null && !identical(move, _move)) {
      _begin(move);
    } else if (move == null && widget.isSettled) {
      _first = _last = _rest;
      _clock.value = 1;
    }
    _move = move;
  }

  void _begin(DayMove move) {
    final motion = TerminalTheme.of(context).motion;
    final side = move.isLater ? 1 : -1;
    if (move.isComing) {
      _first = (aside: DayChangeMotion._wayIn * side, opacity: 0);
      _last = _rest;
      _curve = curveAfter(move.delay, motion.dayIn, motion.glide);
      _clock.duration = move.delay + motion.dayIn;
    } else {
      _first = _seen;
      _last = (aside: -DayChangeMotion._wayOut * side, opacity: 0);
      _curve = motion.leave;
      _clock.duration = motion.dayOut;
    }
    _clock.forward(from: 0);
  }
}
