import 'dart:math';
import 'dart:ui';

/// The part of its time during which a card that flies is lifted.
const double liftedShare = 0.62;

/// The longest that a flight takes.
const Duration longestFlight = Duration(milliseconds: 760);

const Duration _shortestFlight = Duration(milliseconds: 440);
const double _millisecondsPerPixel = 0.32;

// The browser goes straight from each of these poses to the next one.
const int _steps = 32;

// How high the way bends: a part of the distance, up to so many pixels.
const double _arcShare = 0.15;
const double _highestArc = 10;

// How large the card is in the middle of the way.
const double _largestScale = 1.02;

/// How long a card flies to a place that is [distance] away, in pixels.
Duration flightDuration(double distance) {
  final way = Duration(
    microseconds:
        (distance * _millisecondsPerPixel * Duration.microsecondsPerMillisecond)
            .round(),
  );
  final whole = _shortestFlight + way;
  return whole < longestFlight ? whole : longestFlight;
}

/// Where the corner of a card is seen, and how large the card is around its
/// center, when [progress] of the time of its flight is gone, from 0 to 1.
({Offset at, double scale}) flightPose(
  Offset from,
  Offset to,
  double progress,
) {
  final step = clampDouble(progress, 0, 1) * _steps;
  final before = min(step.floor(), _steps - 1);
  final a = _poseAt(from, to, before / _steps);
  final b = _poseAt(from, to, (before + 1) / _steps);
  final way = step - before;
  return (
    at: a.at + (b.at - a.at) * way,
    scale: a.scale + (b.scale - a.scale) * way,
  );
}

/// A pose on the curve that begins in [from], is pulled up by a point over the
/// middle of the way, and ends in [to].
({Offset at, double scale}) _poseAt(Offset from, Offset to, double time) {
  final gone = _speedUpAndSlowDown(time);
  final left = 1 - gone;
  final start = from - to;
  final arc = min(_highestArc, start.distance * _arcShare);
  final pull = start / 2 - Offset(0, 2 * arc);
  return (
    at: to + start * (left * left) + pull * (2 * left * gone),
    scale: 1 + (_largestScale - 1) * sin(pi * gone),
  );
}

double _speedUpAndSlowDown(double time) {
  return time < 0.5
      ? 4 * pow(time, 3).toDouble()
      : 1 - pow(2 - 2 * time, 3) / 2;
}
