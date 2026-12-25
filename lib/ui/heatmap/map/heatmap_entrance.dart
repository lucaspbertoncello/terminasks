import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';
import 'package:terminasks/ui/theme/terminal_motion.dart';

/// How far the days of the heatmap are on their way in, week by week, each one
/// a little after the one before.
///
/// It is over until it starts, and nothing ticks after its end.
class HeatmapEntrance extends ChangeNotifier {
  /// Creates it with every week in its place.
  HeatmapEntrance(TickerProvider vsync) {
    _ticker = vsync.createTicker(_advance);
  }

  late final Ticker _ticker;

  // Null while it is over.
  TerminalMotion? _motion;
  int _columns = 0;
  Duration _now = Duration.zero;

  /// Whether every week is in its place.
  bool get isOver => _motion == null;

  /// Brings so many [columns] in from nothing, unless [motion] is reduced.
  void start(int columns, TerminalMotion motion) {
    if (motion.isReduced) {
      return;
    }
    _columns = columns;
    _motion = motion;
    _ticker.start();
  }

  /// Puts every week in its place at once.
  void finish() {
    if (isOver) {
      return;
    }
    _motion = null;
    _ticker.stop();
    notifyListeners();
  }

  /// How far the week in [column] is, from 0, not seen yet, to 1, in its place.
  double at(int column) {
    final motion = _motion;
    if (motion == null) {
      return 1;
    }
    final elapsed = _now - motion.cellInStep * column;
    final share = elapsed.inMicroseconds / motion.cellIn.inMicroseconds;
    return motion.glide.transform(share.clamp(0, 1));
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  void _advance(Duration elapsed) {
    _now = elapsed;
    if (at(_columns - 1) == 1) {
      finish();
    } else {
      notifyListeners();
    }
  }
}
