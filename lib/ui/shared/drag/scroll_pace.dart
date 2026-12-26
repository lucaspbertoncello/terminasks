import 'dart:async';

import 'package:flutter/scheduler.dart';

/// Scrolls at each frame while something is dragged near an edge, also with the
/// mouse still.
class ScrollPace {
  /// Creates it, following the frames of [vsync]. It calls [scroll] with the
  /// time that went by, until it says that there is nowhere to go.
  ScrollPace({required TickerProvider vsync, required this.scroll}) {
    _ticker = vsync.createTicker(_pass);
  }

  /// Scrolls for a time. Gives whether something goes on.
  final bool Function(Duration time) scroll;

  late final Ticker _ticker;
  Duration _last = Duration.zero;

  /// The mouse moved.
  void follow() {
    if (!_ticker.isActive && scroll(Duration.zero)) {
      _last = Duration.zero;
      unawaited(_ticker.start());
    }
  }

  /// Nothing is dragged anymore.
  void stop() => _ticker.stop();

  /// Lets the frames go.
  void dispose() => _ticker.dispose();

  void _pass(Duration elapsed) {
    final time = elapsed - _last;
    _last = elapsed;
    if (!scroll(time)) {
      _ticker.stop();
    }
  }
}
