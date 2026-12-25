import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/data/clock/read_now_provider.dart';

/// The current moment, to the minute: what the screen shows as now.
final NotifierProvider<NowNotifier, DateTime> nowProvider = NotifierProvider(
  NowNotifier.new,
);

/// Reads the clock of the app from time to time.
class NowNotifier extends Notifier<DateTime> {
  static const Duration _interval = Duration(seconds: 15);

  @override
  DateTime build() {
    final readNow = ref.watch(readNowProvider);
    // The same minute gives an equal value, which tells no one.
    void read() => state = _toMinute(readNow());

    final timer = Timer.periodic(_interval, (_) => read());
    // A hidden app, or a computer that slept, may be far behind.
    final lifecycle = AppLifecycleListener(onShow: read, onResume: read);
    ref.onDispose(() {
      timer.cancel();
      lifecycle.dispose();
    });
    return _toMinute(readNow());
  }

  // Not built again without the seconds: in the hour that repeats when summer
  // time ends, that could be the other one.
  DateTime _toMinute(DateTime moment) => moment.subtract(
    Duration(
      seconds: moment.second,
      milliseconds: moment.millisecond,
      microseconds: moment.microsecond,
    ),
  );
}
