import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/data/clock/read_now_provider.dart';
import 'package:terminasks/ui/shared/motion/is_window_hidden.dart';

/// The current moment, to the second, for what counts the seconds on screen.
///
/// It runs only while somebody watches it and the app is visible.
final NotifierProvider<SecondNotifier, DateTime> secondProvider =
    NotifierProvider.autoDispose(SecondNotifier.new);

/// Reads the clock of the app at the start of each of its seconds.
class SecondNotifier extends Notifier<DateTime> {
  static const Duration _second = Duration(seconds: 1);

  Timer? _timer;

  @override
  DateTime build() {
    final now = ref.watch(readNowProvider)();
    final lifecycle = AppLifecycleListener(onHide: _stop, onShow: _tick);
    ref.onDispose(() {
      _stop();
      lifecycle.dispose();
    });
    if (!isWindowHidden()) {
      _waitForNext(now);
    }
    return _toSecond(now);
  }

  void _tick() {
    final now = ref.read(readNowProvider)();
    // The same second gives an equal value, which tells no one.
    state = _toSecond(now);
    _waitForNext(now);
  }

  // Not a periodic timer: it would tell each second as late as the first one,
  // and go on being late after a clock that was set.
  void _waitForNext(DateTime now) {
    _timer = Timer(_second - _goneOf(now), _tick);
  }

  void _stop() => _timer?.cancel();

  DateTime _toSecond(DateTime moment) => moment.subtract(_goneOf(moment));

  // How much of its second has gone. Not from a moment built again without the
  // fraction: in the hour that repeats when summer time ends, that one may be
  // an hour away.
  Duration _goneOf(DateTime moment) => Duration(
    milliseconds: moment.millisecond,
    microseconds: moment.microsecond,
  );
}
