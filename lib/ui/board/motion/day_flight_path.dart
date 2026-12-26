import 'dart:ui';

import 'package:terminasks/ui/theme/terminal_motion.dart';

/// How a card on its way to another day is seen: how far its center is from
/// where the card was, how large and how tilted it is around it, and how much
/// is seen of it, from 0 to 1.
typedef DayFlightPose = ({
  Offset by,
  double scale,
  double degrees,
  double opacity,
});

// Up to here the card rises; from here on it falls into the tab.
const double _peakShare = 0.35;

// At the peak: the part of the way that is gone, how much higher than it the
// card is, how large and how tilted.
const double _peakWay = 0.3;
const double _peakRise = 28;
const double _peakScale = 0.92;
const double _peakDegrees = -2;

// How large the card is in the tab.
const double _lastScale = 0.1;

// Up to here a card that arrives comes near its place; from here on it settles
// there.
const double _nearShare = 0.62;

// Then: the part of the way that is left, and how large the card is.
const double _nearWay = 0.25;
const double _nearScale = 0.97;

const DayFlightPose _rest = (by: Offset.zero, scale: 1, degrees: 0, opacity: 1);

/// The pose of the card that was in [card] when [progress] of its flight to the
/// middle of [tab] is gone, from 0 to 1.
DayFlightPose departurePose(Rect card, Rect tab, double progress) {
  final way = tab.center - card.center;
  final peak = (
    by: way * _peakWay - const Offset(0, _peakRise),
    scale: _peakScale,
    degrees: _peakDegrees,
    opacity: 1.0,
  );
  final gone = const TerminalMotion(isReduced: false).away
      .transform(clampDouble(progress, 0, 1));
  return gone < _peakShare
      ? _between(_rest, peak, gone / _peakShare)
      : _between(peak, (
          by: way,
          scale: _lastScale,
          degrees: 0,
          opacity: 0,
        ), (gone - _peakShare) / (1 - _peakShare));
}

/// The pose of a card on its way from the middle of [tab] to its place, in
/// [card], when [progress] of its flight is gone, from 0 to 1.
DayFlightPose arrivalPose(Rect card, Rect tab, double progress) {
  final way = tab.center - card.center;
  final near = (
    by: way * _nearWay,
    scale: _nearScale,
    degrees: 0.0,
    opacity: 1.0,
  );
  final gone = const TerminalMotion(isReduced: false).arrive
      .transform(clampDouble(progress, 0, 1));
  return gone < _nearShare
      ? _between(
          (by: way, scale: _lastScale, degrees: 0, opacity: 0),
          near,
          gone / _nearShare,
        )
      : _between(near, _rest, (gone - _nearShare) / (1 - _nearShare));
}

DayFlightPose _between(DayFlightPose a, DayFlightPose b, double way) {
  double mix(double from, double to) => from + (to - from) * way;
  return (
    by: a.by + (b.by - a.by) * way,
    scale: mix(a.scale, b.scale),
    degrees: mix(a.degrees, b.degrees),
    opacity: mix(a.opacity, b.opacity),
  );
}
