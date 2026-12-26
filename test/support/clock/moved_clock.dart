import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

/// A clock for the app that stands still until the test moves it.
final class MovedClock {
  /// Creates the clock, stopped at [time].
  MovedClock(this.time);

  /// The time it shows. The app only reads it from time to time.
  DateTime time;

  /// Reads it.
  DateTime read() => time;

  /// Goes to [moment], which the app reads at once, as it does when the window
  /// gets the focus back.
  void reach(WidgetTester tester, DateTime moment) {
    time = moment;
    const [
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ].forEach(tester.binding.handleAppLifecycleStateChanged);
  }

  /// Goes to [moment], and gives the app the time to read it by itself.
  Future<void> pass(WidgetTester tester, DateTime moment) {
    time = moment;
    return tester.pump(const Duration(seconds: 15));
  }
}
