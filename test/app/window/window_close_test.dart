import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/app/window/window_manager_app_window.dart';

import '../../support/platform/run_on.dart';
import '../../support/platform/window_channel.dart';

void main() {
  setUp(() => answerWindowCalls((_) async => true));

  for (final (platform, expected) in [
    (TargetPlatform.windows, 0),
    (TargetPlatform.macOS, 0),
    // Only there does the library keep Flutter from asking the app.
    (TargetPlatform.linux, 1),
  ]) {
    test('closing the window on ${platform.name} asks the app $expected times '
        'in the place of Flutter', () async {
      runOn(platform);
      var asks = 0;
      await WindowManagerAppWindow.open(askToEnd: () async => asks++);

      await emitWindowEvent('close');

      expect(asks, expected);
    });
  }

  test('closing again asks only once the app answered', () async {
    runOn(TargetPlatform.linux);
    final answers = <Completer<void>>[];
    await WindowManagerAppWindow.open(
      askToEnd: () {
        answers.add(Completer());
        return answers.last.future;
      },
    );

    await emitWindowEvent('close');
    await emitWindowEvent('close');
    expect(answers, hasLength(1));

    answers.single.complete();
    await pumpEventQueue();
    await emitWindowEvent('close');
    expect(answers, hasLength(2));
  });

  test('what it asks of Flutter leaves the app the time to save', () async {
    runOn(TargetPlatform.linux);
    await WindowManagerAppWindow.open();

    // An end that the app may not hold is an error in a test.
    await emitWindowEvent('close');
    await pumpEventQueue();
  });
}
