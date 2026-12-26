import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/board/columns/place_names.dart';
import 'package:terminasks/ui/board/motion/card_flight.dart';
import 'package:terminasks/ui/board/motion/day_flight_path.dart';
import 'package:terminasks/ui/board/motion/flight_copy.dart';
import 'package:terminasks/ui/board/motion/flight_path.dart';
import 'package:terminasks/ui/shared/motion/motion_places.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';

/// The copy of a card on its way, in a layer that fills the window.
///
/// It looks for the place where it lands at each painting: a column that
/// scrolls takes the arrival along.
class FlyingCard extends StatefulWidget {
  /// Creates the copy of [flight].
  const FlyingCard({required this.flight, required this.onLand, super.key});

  /// Where it comes from and what it shows. Another one takes its place from
  /// the start.
  final CardFlight flight;

  /// The copy got there.
  final VoidCallback onLand;

  @override
  State<FlyingCard> createState() => _FlyingCardState();
}

class _FlyingCardState extends State<FlyingCard>
    with SingleTickerProviderStateMixin {
  // It runs for the delay and for as long as the longest flight: how long this
  // one takes is only known once the window is laid out.
  late final AnimationController _clock = AnimationController(vsync: this)
    ..addListener(_follow);

  MotionPlacesState? _places;

  // How long it flies; null until the end of its first frame.
  Duration? _time;

  late double _width = widget.flight.from.width;

  // How long it stays where it takes off.
  Duration _delay = Duration.zero;

  // How large the flight before this one left it. It gets to its size along the
  // way.
  double _firstScale = 1;

  bool _isLifted = false;
  bool _isMeasuring = false;

  @override
  void initState() {
    super.initState();
    _takeOff();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _places?.resized.removeListener(_measureAfterFrame);
    _places = MotionPlaces.maybeOf(context)
      ?..resized.addListener(_measureAfterFrame);
  }

  @override
  void didUpdateWidget(FlyingCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.flight.id != oldWidget.flight.id) {
      _firstScale = _poseOf(oldWidget.flight).scale;
      _time = null;
      _takeOff();
    }
  }

  @override
  void dispose() {
    _places?.resized.removeListener(_measureAfterFrame);
    _clock.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final CardFlight(:task, :isNarrow) = widget.flight;
    return FlightCopy(
      place: placeOfFlight(widget.flight.task.id),
      task: task,
      isNarrow: isNarrow,
      isLifted: _isLifted,
      width: _width,
      clock: _clock,
      findPose: () => _poseOf(widget.flight),
    );
  }

  void _takeOff() {
    _delay = widget.flight.delay;
    _clock
      ..duration = _delay + longestFlight
      ..forward(from: 0);
    _measureAfterFrame();
  }

  Rect? _findArrival(CardFlight flight) {
    return _places?.shownOf(flight.target ?? placeOfCard(flight.task.id));
  }

  FlightCopyPose _poseOf(CardFlight flight) {
    final CardFlight(:from, :kind) = flight;
    final to = _findArrival(flight) ?? from;
    final progress = _progress;
    final leftOver = (_firstScale - 1) * (1 - clampDouble(progress, 0, 1));
    switch (kind) {
      case FlightKind.toColumn:
        final (:at, :scale) = flightPose(from.topLeft, to.topLeft, progress);
        return (at: at, scale: scale + leftOver, degrees: 0, opacity: 1);
      case FlightKind.toDay:
        final (:by, :scale, :degrees, :opacity) = departurePose(
          from,
          to,
          progress,
        );
        return (
          at: from.topLeft + by,
          scale: scale + leftOver,
          degrees: degrees,
          opacity: opacity,
        );
    }
  }

  /// The part of the time of the flight that is gone; less than 0 in the delay.
  double get _progress {
    final (time, whole) = (_time, _clock.duration);
    if (time == null || whole == null) {
      return 0;
    }
    final gone = whole * _clock.value - _delay;
    return gone.inMicroseconds / time.inMicroseconds;
  }

  /// The part of its time during which it is lifted: one that goes to another
  /// day is so until it is not seen.
  double get _liftedShare {
    return switch (widget.flight.kind) {
      FlightKind.toColumn => liftedShare,
      FlightKind.toDay => 1,
    };
  }

  void _follow() {
    if (_time == null) {
      return;
    }
    final progress = _progress;
    if (progress >= 1) {
      widget.onLand();
    } else if (_isLifted && progress >= _liftedShare) {
      setState(() => _isLifted = false);
    }
  }

  /// The place it goes to may have changed in this frame, and is only known
  /// when the frame ends.
  void _measureAfterFrame() {
    if (_isMeasuring) {
      return;
    }
    _isMeasuring = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _isMeasuring = false;
      if (mounted) {
        _measure();
      }
    });
  }

  void _measure() {
    final CardFlight(:from, :kind) = widget.flight;
    final to = _findArrival(widget.flight) ?? from;
    final isToColumn = kind == FlightKind.toColumn;
    _time ??= isToColumn
        ? flightDuration((to.topLeft - from.topLeft).distance)
        : TerminalTheme.of(context).motion.flyAway;
    final width = isToColumn ? to.width : from.width;
    final isLifted = _progress < _liftedShare;
    if (width != _width || isLifted != _isLifted) {
      setState(() {
        _width = width;
        _isLifted = isLifted;
      });
    }
  }
}
