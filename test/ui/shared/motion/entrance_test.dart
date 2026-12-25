import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/shared/motion/entrance.dart';

import '../../../support/platform/window_visibility.dart';
import '../../../support/pump/pump_themed.dart';

const Duration _delay = Duration(milliseconds: 100);
const Duration _time = Duration(milliseconds: 200);
const Curve _curve = Cubic(0.4, 0, 1, 1);

/// What the last drawing was given.
late Animation<double> _way;
String? _before;

Future<void> _pump(
  WidgetTester tester,
  String cue, {
  bool isNew = false,
  Duration delay = _delay,
  Duration duration = _time,
}) {
  return pumpThemed(
    tester,
    Entrance(
      cue: cue,
      isNew: isNew,
      delay: delay,
      duration: duration,
      curve: _curve,
      builder: (way, before) {
        _way = way;
        _before = before;
        return FadeTransition(opacity: way, child: const SizedBox());
      },
    ),
  );
}

void main() {
  testWidgets('what is first shown is in its place', (tester) async {
    await _pump(tester, 'a');

    expect(_way.value, 1);
    expect(_before, isNull);
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('another cue waits and comes in, knowing the one of before', (
    tester,
  ) async {
    await _pump(tester, 'a');
    await _pump(tester, 'b');

    expect(_before, 'a');
    expect(_way.value, 0);
    await tester.pump(_delay);
    expect(_way.value, closeTo(0, 0.0001));
    await tester.pump(_time * 0.5);
    expect(_way.value, closeTo(_curve.transform(0.5), 0.0001));
    await tester.pump(_time * 0.5 - const Duration(milliseconds: 10));
    expect(_way.value, closeTo(_curve.transform(0.95), 0.0001));
    await tester.pump(const Duration(milliseconds: 10));
    expect(_way.value, 1);
    await tester.pump(const Duration(milliseconds: 1));
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('the same cue does not come in again', (tester) async {
    await _pump(tester, 'a');
    await _pump(tester, 'b');
    await tester.pump(_delay + _time * 0.5);
    final seen = _way.value;

    await _pump(tester, 'b');

    expect(_way.value, seen);
  });

  testWidgets('what is new comes in when it is first shown', (tester) async {
    await _pump(tester, 'a', isNew: true);

    expect(_way.value, 0);
    await tester.pump(_delay + _time);
    expect(_way.value, 1);
  });

  testWidgets('in no time it is there in the same frame', (tester) async {
    await _pump(tester, 'a');
    await _pump(tester, 'b', delay: Duration.zero, duration: Duration.zero);

    expect(_way.value, 1);
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('a window that is hidden, before it or in the middle, shows it '
      'in its place', (tester) async {
    await _pump(tester, 'a');
    await _pump(tester, 'b');
    await tester.pump(_delay);
    hideWindow(tester);
    expect(_way.value, 1);

    await _pump(tester, 'c');
    showWindow(tester);
    await tester.pump();

    expect(_way.value, 1);
    expect(tester.hasRunningAnimations, isFalse);
  });
}
