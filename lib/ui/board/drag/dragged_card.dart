import 'dart:async';
import 'dart:ui' show lerpDouble;

import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';
import 'package:terminasks/domain/tasks/task.dart';
import 'package:terminasks/ui/board/columns/place_names.dart';
import 'package:terminasks/ui/board/drag/card_tilt.dart';
import 'package:terminasks/ui/board/motion/flight_copy.dart';
import 'package:terminasks/ui/shared/motion/motion_places.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';

/// What the copy of a dragged card needs to know: see `CardDrag`.
typedef DraggedCardLook = ({
  Task task,
  Rect from,
  Offset grab,
  bool isNarrow,
  bool isFalling,
});

/// The copy of the card that is dragged, in a layer that fills the window. It
/// hangs from the mouse by the point where it was grabbed, tilted to the side
/// it goes, and falls to the place of the card once it is let go.
class DraggedCard extends StatefulWidget {
  /// Creates the copy.
  const DraggedCard({
    required this.look,
    required this.pointer,
    required this.onLand,
    super.key,
  });

  /// How large it is seen in the hand.
  static const double _heldScale = 1.02;

  /// What it shows and where it came from.
  final DraggedCardLook look;

  /// Where the mouse is, in the window.
  final ValueListenable<Offset> pointer;

  /// It fell all the way.
  final VoidCallback onLand;

  @override
  State<DraggedCard> createState() => _DraggedCardState();
}

class _DraggedCardState extends State<DraggedCard>
    with TickerProviderStateMixin {
  // Its value says nothing: it only tells that the copy has another pose.
  late final AnimationController _clock = AnimationController.unbounded(
    vsync: this,
  );
  late final AnimationController _fall = AnimationController(vsync: this)
    ..addListener(_tell);
  late final Ticker _straightening = createTicker(_straighten);
  final CardTilt _tilt = CardTilt();

  MotionPlacesState? _places;
  late Offset _pointer = widget.pointer.value;
  Duration _lastTick = Duration.zero;

  // The pose from which it falls; null while it is in the hand.
  FlightCopyPose? _letGoAt;

  // It is lifted only after its first frame, for the look to change on the way.
  bool _isLifted = false;

  @override
  void initState() {
    super.initState();
    widget.pointer.addListener(_follow);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        setState(() => _isLifted = true);
      }
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _places = MotionPlaces.maybeOf(context);
  }

  @override
  void didUpdateWidget(DraggedCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.look.isFalling && _letGoAt == null) {
      _letGoAt = _heldPose;
      _straightening.stop();
      _fall.duration = TerminalTheme.of(context).motion.drop;
      // Told only after this frame is built, also when it takes no time.
      unawaited(_fall.forward().then((_) => widget.onLand()));
    }
  }

  @override
  void dispose() {
    widget.pointer.removeListener(_follow);
    _straightening.dispose();
    _fall.dispose();
    _clock.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final (:task, :from, grab: _, :isNarrow, :isFalling) = widget.look;
    final arrival = isFalling ? _arrival : null;
    return FlightCopy(
      cardKey: const ValueKey('dragged'),
      task: task,
      place: placeOfDragged(task.id),
      isNarrow: isNarrow,
      isLifted: _isLifted && !isFalling,
      width: arrival?.width ?? from.width,
      clock: _clock,
      findPose: _findPose,
    );
  }

  /// The place of the card, which the board already gives it. It is looked for
  /// at each painting: a column that scrolls takes it along.
  Rect? get _arrival => _places?.slotOf(placeOfCard(widget.look.task.id));

  FlightCopyPose get _heldPose => (
    at: _pointer - widget.look.grab,
    scale: DraggedCard._heldScale,
    degrees: _tilt.degrees,
    opacity: 1,
  );

  FlightCopyPose _findPose() {
    final start = _letGoAt;
    if (start == null) {
      return _heldPose;
    }
    final to = _arrival?.topLeft ?? start.at;
    final way = TerminalTheme.of(context).motion.glide.transform(_fall.value);
    return (
      at: Offset.lerp(start.at, to, way) ?? to,
      scale: lerpDouble(start.scale, 1, way) ?? 1,
      degrees: lerpDouble(start.degrees, 0, way) ?? 0,
      opacity: 1,
    );
  }

  void _follow() {
    final last = _pointer;
    _pointer = widget.pointer.value;
    if (_letGoAt != null) {
      return;
    }
    if (!TerminalTheme.of(context).motion.isReduced) {
      _tilt.push(_pointer.dx - last.dx);
      if (!_straightening.isActive && !_tilt.isStraight) {
        _lastTick = Duration.zero;
        unawaited(_straightening.start());
      }
    }
    _tell();
  }

  void _straighten(Duration elapsed) {
    _tilt.pass(elapsed - _lastTick);
    _lastTick = elapsed;
    if (_tilt.isStraight) {
      _tilt.settle();
      _straightening.stop();
    }
    _tell();
  }

  void _tell() => _clock.value++;
}
