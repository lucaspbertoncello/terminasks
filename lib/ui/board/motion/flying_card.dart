import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/board/card/task_card_view.dart';
import 'package:terminasks/ui/board/columns/place_names.dart';
import 'package:terminasks/ui/board/motion/card_flight.dart';
import 'package:terminasks/ui/board/motion/flight_path.dart';
import 'package:terminasks/ui/shared/motion/motion_place.dart';
import 'package:terminasks/ui/shared/motion/motion_places.dart';

/// The copy of a card on its way, in a layer that fills the window.
///
/// It looks for the place of the card at each painting: a column that scrolls
/// takes the arrival along.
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
  // It runs for as long as the longest flight: how long this one takes is only
  // known once the window is laid out.
  late final AnimationController _clock = AnimationController(
    vsync: this,
    duration: longestFlight,
  )..addListener(_follow);

  MotionPlacesState? _places;

  // How long it flies; null until the end of its first frame.
  Duration? _time;

  late double _width = widget.flight.from.width;
  bool _isLifted = false;
  bool _isMeasuring = false;

  @override
  void initState() {
    super.initState();
    _clock.forward();
    _measureAfterFrame();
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
      _time = null;
      _clock.forward(from: 0);
      _measureAfterFrame();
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
    return Flow(
      delegate: _FlightDelegate(_findPose, width: _width, repaint: _clock),
      clipBehavior: Clip.none,
      children: [
        // Who takes the card from here is told its place, not how large the
        // flight makes it.
        MotionPlace(
          name: placeOfFlight(task.id),
          child: MatrixTransition(
            animation: _clock,
            onTransform: (_) {
              final scale = _findPose().scale;
              return Matrix4.diagonal3Values(scale, scale, 1);
            },
            child: RepaintBoundary(
              child: TaskCardView.copy(
                task,
                isNarrow: isNarrow,
                isLifted: _isLifted,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Rect? _findArrival() {
    return _places?.shownOf(placeOfCard(widget.flight.task.id));
  }

  ({Offset at, double scale}) _findPose() {
    final from = widget.flight.from.topLeft;
    return flightPose(from, _findArrival()?.topLeft ?? from, _progress);
  }

  /// The part of the time of the flight that is gone.
  double get _progress {
    final time = _time;
    return time == null
        ? 0
        : (longestFlight * _clock.value).inMicroseconds / time.inMicroseconds;
  }

  void _follow() {
    if (_time == null) {
      return;
    }
    final progress = _progress;
    if (progress >= 1) {
      widget.onLand();
    } else if (_isLifted && progress >= liftedShare) {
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
    final from = widget.flight.from;
    final to = _findArrival() ?? from;
    _time ??= flightDuration((to.topLeft - from.topLeft).distance);
    final isLifted = _progress < liftedShare;
    if (to.width != _width || isLifted != _isLifted) {
      setState(() {
        _width = to.width;
        _isLifted = isLifted;
      });
    }
  }
}

/// Puts the copy, [width] wide, where the flight is.
class _FlightDelegate extends FlowDelegate {
  _FlightDelegate(this.findPose, {required this.width, super.repaint});

  final ({Offset at, double scale}) Function() findPose;
  final double width;

  @override
  BoxConstraints getConstraintsForChild(int i, BoxConstraints constraints) {
    return BoxConstraints.tightFor(width: width);
  }

  @override
  void paintChildren(FlowPaintingContext context) {
    final Offset(:dx, :dy) = findPose().at;
    context.paintChild(0, transform: Matrix4.translationValues(dx, dy, 0));
  }

  @override
  bool shouldRelayout(_FlightDelegate oldDelegate) {
    return width != oldDelegate.width;
  }

  @override
  bool shouldRepaint(_FlightDelegate oldDelegate) => false;
}
