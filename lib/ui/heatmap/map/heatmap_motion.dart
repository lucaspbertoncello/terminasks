import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';
import 'package:terminasks/ui/heatmap/map/heatmap_cell.dart';
import 'package:terminasks/ui/heatmap/map/heatmap_cells.dart';
import 'package:terminasks/ui/heatmap/map/heatmap_entrance.dart';
import 'package:terminasks/ui/heatmap/map/heatmap_glow.dart';
import 'package:terminasks/ui/shared/blink/blinking.dart';
import 'package:terminasks/ui/theme/terminal_motion.dart';

/// How a day is at a moment: how much of it is seen, how much of the line
/// inside it is lit, and how big it is, each from 0 to 1.
typedef HeatmapPose = ({double share, double line, double scale});

/// All that moves in the days of a heatmap: the light under the mouse, the
/// entrance and the mark of today, which blinks.
class HeatmapMotion {
  /// Creates them at rest. With [entersInMotion], the first [follow] brings the
  /// days in.
  HeatmapMotion(TickerProvider vsync, {required bool entersInMotion})
    : glow = HeatmapGlow(vsync),
      entrance = HeatmapEntrance(vsync),
      _isToEnter = entersInMotion {
    entrance.addListener(_syncBlink);
  }

  // How much is seen of a day outside the stretch, when it is not lit.
  static const double _outsideShare = 0.5;

  // How big a day is when it starts to come in.
  static const double _firstScale = 0.3;

  /// How lit each day is.
  final HeatmapGlow glow;

  /// How far each week is on its way in.
  final HeatmapEntrance entrance;

  final Blinking _blinking = Blinking(steps: 2);
  bool _isToEnter;
  HeatmapCells? _cells;
  Duration _pace = Duration.zero;

  /// Tells when a day is to be painted again.
  late final Listenable ofDays = Listenable.merge([glow, entrance]);

  /// Tells when the mark of today is to be painted again.
  late final Listenable ofMark = Listenable.merge([ofDays, _blinking]);

  /// Whether the mark of today is lit now, and not the ground of its cell.
  bool get isMarkLit => _blinking.value == 0;

  /// Goes on with [cells] on the screen. Another day goes on with the entrance;
  /// another year is all there. Other cells start the blinking over, lit: whoever
  /// walks to today sees its mark at once.
  void follow(HeatmapCells cells, TerminalMotion motion) {
    final before = _cells;
    if (_isToEnter) {
      entrance.start(cells.year.columns, motion);
    } else if (motion.isReduced || cells.year.year != before?.year.year) {
      entrance.finish();
    }
    _isToEnter = false;
    _cells = cells;
    _pace = motion.todayBlink;
    if (!identical(cells, before)) {
      _blinking.update(pace: _pace, isOn: false);
    }
    _syncBlink();
  }

  /// How [cell], in [place] of the year, is now.
  ///
  /// The open day and what is lit are seen whole also on their way in.
  HeatmapPose poseOf(HeatmapCell cell, int place) {
    final arrived = entrance.at(cell.column);
    final (:light, :line) = glow.at(place);
    final resting = cell.isOpen
        ? 1.0
        : arrived * (cell.isInStretch ? 1 : _outsideShare);
    return (
      share: resting + (1 - resting) * light,
      line: line,
      scale: scaleOf(cell),
    );
  }

  /// How big [cell] is now.
  double scaleOf(HeatmapCell cell) {
    return _firstScale + (1 - _firstScale) * entrance.at(cell.column);
  }

  /// Stops everything.
  void dispose() {
    glow.dispose();
    entrance.dispose();
    _blinking.dispose();
  }

  /// The mark stays lit until every day is in its place.
  void _syncBlink() {
    _blinking.update(
      pace: _pace,
      isOn: _cells?.today != null && entrance.isOver,
    );
  }
}
