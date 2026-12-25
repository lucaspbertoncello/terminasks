import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/shared/blink/blinking.dart';

import '../../../support/platform/window_visibility.dart';

const Duration _pace = Duration(milliseconds: 100);

Blinking _blinking({int steps = 3}) {
  final blinking = Blinking(steps: steps);
  addTearDown(blinking.dispose);
  return blinking;
}

void main() {
  testWidgets('it goes from one step to the next, and from the last to the '
      'first', (tester) async {
    final blinking = _blinking()..update(pace: _pace, isOn: true);
    final told = <int>[];
    blinking.addListener(() => told.add(blinking.value));

    expect(blinking.value, 0);
    await tester.pump(const Duration(milliseconds: 90));
    expect(told, isEmpty);
    await tester.pump(const Duration(milliseconds: 10));
    expect(told, [1]);
    await tester.pump(_pace * 3);

    expect(told, [1, 2, 0, 1]);
  });

  testWidgets('told again to go on, it keeps its pace', (tester) async {
    final blinking = _blinking()..update(pace: _pace, isOn: true);
    await tester.pump(_pace ~/ 2);

    blinking.update(pace: _pace, isOn: true);
    await tester.pump(_pace ~/ 2);

    expect(blinking.value, 1);
  });

  testWidgets('another pace starts the step it is in again', (tester) async {
    final blinking = _blinking()..update(pace: _pace, isOn: true);
    await tester.pump(_pace);
    await tester.pump(_pace ~/ 2);

    blinking.update(pace: _pace * 3, isOn: true);
    expect(blinking.value, 1);
    await tester.pump(const Duration(milliseconds: 290));
    expect(blinking.value, 1);
    await tester.pump(const Duration(milliseconds: 10));

    expect(blinking.value, 2);
  });

  for (final (name, pace, isOn) in [
    ('off', _pace, false),
    ('with no pace, as with motion reduced', Duration.zero, true),
  ]) {
    testWidgets('$name, it rests on the first step', (tester) async {
      final blinking = _blinking()..update(pace: _pace, isOn: true);
      await tester.pump(_pace);
      expect(blinking.value, 1);
      var told = 0;
      blinking
        ..addListener(() => told++)
        ..update(pace: pace, isOn: isOn);

      expect(blinking.value, 0);
      expect(told, 1);
      await tester.pump(_pace * 4);
      expect(told, 1);
    });
  }

  testWidgets('it rests while the window is hidden, and starts again from the '
      'first step', (tester) async {
    final blinking = _blinking()..update(pace: _pace, isOn: true);
    await tester.pump(_pace);
    expect(blinking.value, 1);

    hideWindow(tester);
    expect(blinking.value, 0);
    await tester.binding.delayed(_pace * 4);
    expect(blinking.value, 0);
    showWindow(tester);

    await tester.pump(const Duration(milliseconds: 90));
    expect(blinking.value, 0);
    await tester.pump(const Duration(milliseconds: 10));
    expect(blinking.value, 1);
  });

  testWidgets('one that is off does not start when the window comes back', (
    tester,
  ) async {
    final blinking = _blinking()..update(pace: _pace, isOn: true);
    await tester.pump(_pace);
    expect(blinking.value, 1);
    blinking.update(pace: _pace, isOn: false);

    hideWindow(tester);
    showWindow(tester);
    await tester.pump(_pace);

    expect(blinking.value, 0);
  });
}
