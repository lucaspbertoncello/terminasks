import 'package:flutter/animation.dart';
import 'package:flutter/rendering.dart';

/// Takes boxes from where they were seen to where the layout puts them.
///
/// Only what is seen of a box moves: its place in the layout is the new one all
/// along.
class MotionSlides {
  /// Creates the slides, which follow the frames of [_vsync].
  MotionSlides(this._vsync);

  // The least that counts as another place, in pixels.
  static const double _leastMove = 0.5;

  final TickerProvider _vsync;
  final Map<RenderBox, _Slide> _slides = {};
  final Set<AnimationController> _movements = {};

  /// Takes each box of [from] from the corner it is paired with, in the window,
  /// to where the next layout puts it. The movement they were in ends there.
  ///
  /// Without a [duration], all of them are in their places at once.
  void start(
    Map<RenderBox, Offset> from, {
    required Duration duration,
    required Curve curve,
  }) {
    final movement = from.isEmpty || duration == Duration.zero
        ? null
        : _newMovement(duration);
    for (final MapEntry(key: box, value: corner) in from.entries) {
      if (movement == null) {
        _slides.remove(box);
      } else {
        _slides[box] = _Slide(movement, curve, corner);
      }
      // Its slot may change without it being laid out or painted again.
      box.markNeedsPaint();
    }
    _dropUnused();
    movement?.forward();
  }

  /// How far from its slot [box] is seen now.
  Offset shiftOf(RenderBox box) {
    final slide = _slides[box];
    if (slide == null) {
      return Offset.zero;
    }
    final distance = slide.distance ?? _distanceOf(box, slide);
    return distance * (1 - slide.curve.transform(slide.movement.value));
  }

  /// Takes the slot that [box] has now, in a window that is laid out, as the
  /// one that it goes to.
  void aim(RenderBox box) {
    final slide = _slides[box];
    if (slide == null || slide.distance != null) {
      return;
    }
    final distance = _distanceOf(box, slide);
    if (distance.distance < _leastMove) {
      _slides.remove(box);
    } else {
      slide.distance = distance;
    }
  }

  /// Lets [box] go, which is not in the window anymore.
  void forget(RenderBox box) => _slides.remove(box);

  /// Ends every slide.
  void dispose() {
    _slides.clear();
    _dropUnused();
  }

  AnimationController _newMovement(Duration duration) {
    final movement = AnimationController(vsync: _vsync, duration: duration);
    movement
      ..addListener(() {
        for (final box in _boxesOf(movement)) {
          box.markNeedsPaint();
        }
      })
      ..addStatusListener((status) {
        if (status.isCompleted) {
          _end(movement);
        }
      });
    _movements.add(movement);
    return movement;
  }

  void _end(AnimationController movement) {
    for (final box in _boxesOf(movement)) {
      _slides.remove(box);
      // The screen reader may have been told where it was seen on the way.
      box.markNeedsSemanticsUpdate();
    }
    _dropUnused();
  }

  List<RenderBox> _boxesOf(AnimationController movement) {
    return [
      for (final MapEntry(key: box, value: slide) in _slides.entries)
        if (slide.movement == movement) box,
    ];
  }

  void _dropUnused() {
    final used = {for (final slide in _slides.values) slide.movement};
    for (final movement in _movements.difference(used)) {
      _movements.remove(movement);
      movement.dispose();
    }
  }

  Offset _distanceOf(RenderBox box, _Slide slide) {
    return slide.from - box.localToGlobal(Offset.zero);
  }
}

/// A box on its way from the corner [from], in the window.
class _Slide {
  _Slide(this.movement, this.curve, this.from);

  final AnimationController movement;
  final Curve curve;
  final Offset from;

  /// From the slot to [from]; null until the window is laid out.
  Offset? distance;
}
