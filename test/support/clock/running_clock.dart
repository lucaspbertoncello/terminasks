import 'package:flutter_test/flutter_test.dart';

import '../oracle/measured_moment.dart';

/// A clock for the app that goes with the time of the test, from [start], or
/// else from [measuredMoment].
DateTime Function() runningClock(WidgetTester tester, {DateTime? start}) {
  final clock = tester.binding.clock;
  final beginning = clock.now();
  return () => (start ?? measuredMoment).add(clock.now().difference(beginning));
}
