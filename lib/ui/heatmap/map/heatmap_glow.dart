import 'dart:ui' show lerpDouble;

import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';
import 'package:terminasks/ui/heatmap/map/heatmap_cells.dart';
import 'package:terminasks/ui/theme/terminal_motion.dart';

/// How lit a cell is, from 0 to 1: how much of what the stretch of the open day
/// leaves out of it is seen again, and how much of the line inside it.
typedef HeatmapLight = ({double light, double line});

/// How lit each cell of the heatmap is.
///
/// The cells of a stretch are always lit alike, so it keeps one light for each
/// stretch on its way, and a single clock for all of them.
class HeatmapGlow extends ChangeNotifier {
  /// Creates it with every cell out.
  HeatmapGlow(TickerProvider vsync) {
    _ticker = vsync.createTicker(_advance);
  }

  static const HeatmapLight _out = (light: 0, line: 0);
  static const HeatmapLight _whole = (light: 1, line: 1);

  late final Ticker _ticker;

  // The ones that are lit, on their way there or still going out.
  final Map<HeatmapStretch, _Way> _ways = {};
  HeatmapStretch? _lit;

  // The time of the clock, which starts at zero whenever something moves.
  Duration _now = Duration.zero;

  /// Lights [stretch] up and puts the one that was lit out, little by little,
  /// each from where it is. None is lit with null.
  void moveTo(HeatmapStretch? stretch, TerminalMotion motion) {
    if (motion.isReduced) {
      show(stretch);
      return;
    }
    if (stretch == _lit) {
      return;
    }
    final before = _lit;
    _lit = stretch;
    if (before != null) {
      _send(before, _out, motion);
    }
    if (stretch != null) {
      _send(stretch, _whole, motion);
    }
    if (!_ticker.isActive) {
      _ticker.start();
    }
  }

  /// Lights only [stretch], at once. None is lit with null.
  void show(HeatmapStretch? stretch) {
    _lit = stretch;
    _rest();
    notifyListeners();
  }

  /// How lit the cell in [place] of the year is, from 0.
  HeatmapLight at(int place) {
    for (final MapEntry(key: stretch, value: way) in _ways.entries) {
      if (place >= stretch.first && place <= stretch.last) {
        return way.at(_now);
      }
    }
    return _out;
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  void _send(HeatmapStretch stretch, HeatmapLight end, TerminalMotion motion) {
    _ways[stretch] = _Way(
      from: at(stretch.first),
      to: end,
      start: _now,
      motion: motion,
    );
  }

  void _advance(Duration elapsed) {
    _now = elapsed;
    if (_ways.values.every((way) => way.isOverAt(elapsed))) {
      _rest();
    } else {
      _ways.removeWhere((stretch, way) {
        return stretch != _lit && way.isOverAt(elapsed);
      });
    }
    notifyListeners();
  }

  /// Leaves only the lit stretch, whole, and stops the clock.
  void _rest() {
    _ticker.stop();
    _now = Duration.zero;
    _ways.clear();
    if (_lit case final stretch?) {
      _ways[stretch] = const _Way.still(_whole);
    }
  }
}

/// The light of a stretch on its way from one value to another.
class _Way {
  const _Way({
    required this.from,
    required this.to,
    required this.start,
    required TerminalMotion this.motion,
  });

  const _Way.still(HeatmapLight light)
    : from = light,
      to = light,
      start = Duration.zero,
      motion = null;

  final HeatmapLight from;
  final HeatmapLight to;
  final Duration start;

  // Null in one that goes nowhere.
  final TerminalMotion? motion;

  HeatmapLight at(Duration now) {
    final motion = this.motion;
    if (motion == null) {
      return to;
    }
    double go(double from, double to, Duration whole) {
      final share = (now - start).inMicroseconds / whole.inMicroseconds;
      final part = motion.soft.transform(share.clamp(0, 1));
      return lerpDouble(from, to, part) ?? to;
    }

    return (
      light: go(from.light, to.light, motion.cellLight),
      line: go(from.line, to.line, motion.cellLine),
    );
  }

  bool isOverAt(Duration now) {
    final motion = this.motion;
    return motion == null ||
        now - start >= motion.cellLight && now - start >= motion.cellLine;
  }
}
