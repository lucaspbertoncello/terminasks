import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/board/columns/place_names.dart';
import 'package:terminasks/ui/board/motion/arrival_move.dart';
import 'package:terminasks/ui/board/motion/day_flight_path.dart';
import 'package:terminasks/ui/board/motion/late_ring_painter.dart';
import 'package:terminasks/ui/shared/motion/motion_places.dart';
import 'package:terminasks/ui/theme/terminal_motion.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';

/// Brings a late card from the tab of its new day to its place, and then puts a
/// red ring around it, which fades.
///
/// It is the card itself, and not a copy: its column cuts what is still outside
/// of it.
class CardArrival extends StatefulWidget {
  /// Creates the arrival of [child], the card of the task [id].
  const CardArrival({
    required this.id,
    required this.move,
    required this.isSettled,
    required this.child,
    super.key,
  });

  /// The id of the task.
  final String id;

  /// What to do; another one begins from the start. Null lets the last one end.
  final ArrivalMove? move;

  /// Whether a card with nothing to do is in its place at once.
  final bool isSettled;

  /// The card.
  final Widget child;

  @override
  State<CardArrival> createState() => _CardArrivalState();
}

class _CardArrivalState extends State<CardArrival>
    with SingleTickerProviderStateMixin {
  // It runs for the wait, for the way and for the ring.
  late final AnimationController _clock = AnimationController(
    vsync: this,
    value: 1,
  )..addListener(_follow);

  // The last one that began, and whether it is still to be told that it ended.
  ArrivalMove? _move;
  bool _isOnItsWay = false;

  // Where it goes, and where it comes from.
  Rect _place = Rect.zero;
  Rect _tab = Rect.zero;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _obey();
  }

  @override
  void didUpdateWidget(CardArrival oldWidget) {
    super.didUpdateWidget(oldWidget);
    _obey();
  }

  @override
  void dispose() {
    _tellLanded(isInPlace: false);
    _clock.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = TerminalTheme.of(context).colors;
    return MatrixTransition(
      animation: _clock,
      onTransform: (_) {
        final (:by, :scale, degrees: _, opacity: _) = _pose;
        return Matrix4.translationValues(by.dx, by.dy, 0)
          ..scaleByDouble(scale, scale, 1, 1);
      },
      child: FadeTransition(
        opacity: _clock.drive(
          Animatable<double>.fromCallback((_) => _pose.opacity),
        ),
        child: CustomPaint(
          key: const ValueKey('lateRing'),
          foregroundPainter: LateRingPainter(
            colors.red,
            clock: _clock,
            findStrength: () => 1 - _motion.glide.transform(_ringShare),
          ),
          child: widget.child,
        ),
      ),
    );
  }

  TerminalMotion get _motion => TerminalTheme.of(context).motion;

  DayFlightPose get _pose => arrivalPose(_place, _tab, _wayShare);

  /// The time since it began.
  Duration get _gone => (_clock.duration ?? Duration.zero) * _clock.value;

  /// The part of the way that is gone.
  double get _wayShare => _shareOf(_motion.flyIn, since: _delay);

  /// The part of the time of the ring that is gone.
  double get _ringShare {
    final motion = _motion;
    return _wayShare < 1
        ? 1
        : _shareOf(motion.lateRing, since: _delay + motion.flyIn);
  }

  Duration get _delay => _move?.delay ?? Duration.zero;

  /// The part of [time], which begins after [since], that is gone.
  double _shareOf(Duration time, {required Duration since}) {
    if (_clock.isCompleted || time == Duration.zero) {
      return 1;
    }
    final part = (_gone - since).inMicroseconds / time.inMicroseconds;
    return part.clamp(0, 1);
  }

  void _obey() {
    final move = widget.move;
    if (move != null && !identical(move, _move)) {
      _begin(move);
    } else if (move == null && widget.isSettled) {
      _isOnItsWay = false;
      _clock.value = 1;
    }
  }

  void _begin(ArrivalMove move) {
    final places = MotionPlaces.maybeOf(context);
    final place = places?.slotOf(placeOfCard(widget.id));
    final tab = places?.shownOf(move.from);
    _tellLanded(isInPlace: false);
    _move = move;
    _isOnItsWay = true;
    // One that has nowhere to come from appears in its place.
    _place = place ?? Rect.zero;
    _tab = place == null || tab == null ? _place : tab;
    final motion = _motion;
    _clock
      ..duration = move.delay + motion.flyIn + motion.lateRing
      ..forward(from: 0);
  }

  void _follow() {
    if (_isOnItsWay && _wayShare == 1) {
      _tellLanded(isInPlace: true);
    }
  }

  /// Tells that the card is not on its way anymore, once what is happening
  /// ends: the screen may be being built. It got there when it [isInPlace].
  void _tellLanded({required bool isInPlace}) {
    if (_isOnItsWay) {
      _isOnItsWay = false;
      if (_move case final move?) {
        scheduleMicrotask(() => move.onLand(isInPlace: isInPlace));
      }
    }
  }
}
