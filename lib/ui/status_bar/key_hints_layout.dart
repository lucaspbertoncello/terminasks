import 'package:terminasks/ui/shared/key_cap/key_cap.dart';
import 'package:terminasks/ui/theme/terminal_metrics.dart';
import 'package:terminasks/ui/theme/terminal_typography.dart';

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

/// Gives the place of each of [hints] in a line that begins at [start], which
/// is counted from a whole pixel and may be a fraction of one.
///
/// The places are counted in exact pixels, as today's app lays them out, and
/// only then moved to whole ones: rounding each width by itself would carry the
/// error on to the hints after it.
List<KeyHintPlace> placeKeyHints(
  TerminalMetrics metrics,
  TerminalTypography typography,
  List<KeyHint> hints, {
  required double start,
}) {
  final places = <KeyHintPlace>[];
  var next = start;
  for (final (:keys, :name) in hints) {
    final left = metrics.snap(next);
    final caps = <double>[];
    var at = next;
    for (final key in keys) {
      caps.add(metrics.snap(at) - left);
      at += KeyCap.widthOf(typography, key) + _capGap;
    }
    at += _nameGap - _capGap;
    final end = at + name.length * metrics.smallCharacter;
    places.add((
      left: left,
      width: metrics.snap(end) - left,
      caps: caps,
      name: metrics.snap(at) - left,
    ));
    next = end + _hintGap;
  }
  return places;
}

const double _capGap = 4;
const double _nameGap = 7;
const double _hintGap = 18;
