import 'dart:math';

import 'package:terminasks/ui/shared/key_cap/key_cap.dart';
import 'package:terminasks/ui/theme/terminal_metrics.dart';

/// A hint of the status bar: the names of some keys, and what they do.
typedef KeyHint = ({List<String> keys, String name});

/// Where a hint starts and how wide it is, and where each cap and the name
/// start inside of it.
typedef KeyHintPlace = ({
  double left,
  double width,
  List<double> caps,
  double name,
});

/// Gives the place of each of [hints] in a line, counted from its left side.
///
/// The places are counted in exact pixels, as today's app lays them out, and
/// only then moved to whole ones: rounding each width by itself would carry the
/// error on to the hints after it.
List<KeyHintPlace> placeKeyHints(TerminalMetrics metrics, List<KeyHint> hints) {
  final places = <KeyHintPlace>[];
  var start = 0.0;
  for (final (:keys, :name) in hints) {
    final left = metrics.snap(start);
    final caps = <double>[];
    var at = start;
    for (final key in keys) {
      caps.add(metrics.snap(at) - left);
      at += _capWidth(metrics, key) + _capGap;
    }
    at += _nameGap - _capGap;
    final end = at + name.length * metrics.smallCharacter;
    places.add((
      left: left,
      width: metrics.snap(end) - left,
      caps: caps,
      name: metrics.snap(at) - left,
    ));
    start = end + _hintGap;
  }
  return places;
}

const double _capGap = 4;
const double _nameGap = 7;
const double _hintGap = 18;

// The padding and the border of a cap, at both sides.
const double _capEdges = 12;

double _capWidth(TerminalMetrics metrics, String key) {
  return max(KeyCap.size, key.length * metrics.smallCharacter + _capEdges);
}
