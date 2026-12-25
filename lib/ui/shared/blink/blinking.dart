import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// The clock of what blinks: its value jumps from one step to the next, from 0,
/// and from the last one back to the first.
///
/// While it is off, or the window is not seen, it stands at the first step and
/// nothing waits. It tells only when the step changes, for the drawing to be
/// painted again without being built.
class Blinking extends ChangeNotifier implements ValueListenable<int> {
  /// Creates it off, with so many [steps].
  Blinking({required this.steps}) {
    _lifecycle = AppLifecycleListener(onStateChange: (_) => _sync());
  }

  /// How many steps there are before it starts over.
  final int steps;

  late final AppLifecycleListener _lifecycle;
  Duration _pace = Duration.zero;
  bool _isOn = false;
  Timer? _timer;
  int _step = 0;

  @override
  int get value => _step;

  /// Goes on with [pace] for each step while [isOn]. A pace of zero, as all the
  /// durations are when motion is reduced, keeps it still; another pace starts
  /// the step it is in again.
  void update({required Duration pace, required bool isOn}) {
    if (pace != _pace) {
      _stop();
    }
    _pace = pace;
    _isOn = isOn;
    _sync();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _lifecycle.dispose();
    super.dispose();
  }

  void _sync() {
    final isSeen = WidgetsBinding.instance.framesEnabled;
    if (_isOn && isSeen && _pace > Duration.zero) {
      _timer ??= Timer.periodic(_pace, (_) => _goTo((_step + 1) % steps));
      return;
    }
    _stop();
    _goTo(0);
  }

  void _stop() {
    _timer?.cancel();
    _timer = null;
  }

  void _goTo(int step) {
    if (step != _step) {
      _step = step;
      notifyListeners();
    }
  }
}
