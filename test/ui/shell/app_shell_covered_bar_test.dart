import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/board/layer/board_layer.dart';
import 'package:terminasks/ui/status_bar/status_message_provider.dart';

import '../../support/pump/pump_command_line.dart';
import '../../support/pump/pump_layers.dart';
import '../../support/pump/pump_shell.dart';
import '../../support/tasks/sample_task.dart';

const Duration _instant = Duration(milliseconds: 1);
const Duration _usual = Duration(milliseconds: 2600);
const Duration _long = Duration(seconds: 7);
const Duration _covered = Duration(seconds: 10);

StatusMessageNotifier _messages(WidgetTester tester) {
  return tester.container().read(statusMessageProvider.notifier);
}

/// The message of the bar, whether it is seen or covered.
String? _shown(WidgetTester tester) {
  return tester.container().read(statusMessageProvider)?.text;
}

/// Expects [text] to be on the bar for exactly [time] more.
Future<void> _expectFor(WidgetTester tester, String text, Duration time) async {
  expect(_shown(tester), text);
  await tester.pump(time - _instant);
  expect(_shown(tester), text);
  await tester.pump(_instant);
  expect(_shown(tester), isNot(text));
}

/// Puts [layer], which takes the place of the messages, over the bar.
Future<void> _cover(WidgetTester tester, BoardLayer layer) async {
  layersOf(tester).open(layer);
  await tester.pump();
}

Future<void> _uncover(WidgetTester tester) async {
  layersOf(tester).finish();
  await tester.pump();
  // The ones that waited come a moment later.
  await tester.pump(Duration.zero);
}

void main() {
  for (final (name, layer) in <(String, BoardLayer)>[
    ('the command line', const CommandLineLayer()),
    ('the question of whether to delete', DeleteQuestionLayer(sampleTask())),
  ]) {
    testWidgets('one that waits its turn does not pass under $name, and then '
        'stays its whole time', (tester) async {
      await pumpShell(tester);
      await _cover(tester, layer);

      _messages(tester).showWhenFree('sem cópia', duration: _long);
      await tester.pump(_covered);
      expect(_shown(tester), isNull);
      expect(
        tester.takeAnnouncements().map((said) => said.message),
        isNot(contains('sem cópia')),
      );

      await _uncover(tester);
      await _expectFor(tester, 'sem cópia', _long);
      expect(_shown(tester), isNull);
    });

    testWidgets('one that was on the bar when $name covered it comes back for '
        'its whole time', (tester) async {
      await pumpShell(tester);
      _messages(tester).showWhenFree('sem cópia', duration: _long);
      await tester.pump(const Duration(seconds: 1));

      await _cover(tester, layer);
      expect(_shown(tester), isNull);
      await tester.pump(_covered);

      await _uncover(tester);
      await _expectFor(tester, 'sem cópia', _long);
      expect(_shown(tester), isNull);
    });

    testWidgets('two that wait under $name come in their order', (
      tester,
    ) async {
      await pumpShell(tester);
      await _cover(tester, layer);

      _messages(tester)
        ..showWhenFree('primeira')
        ..showWhenFree('segunda');
      await tester.pump(_covered);
      expect(_shown(tester), isNull);

      await _uncover(tester);
      await _expectFor(tester, 'primeira', _usual);
      await _expectFor(tester, 'segunda', _usual);
      expect(_shown(tester), isNull);
    });
  }

  testWidgets('what the line answers at once is told before the one that '
      'waited under it', (tester) async {
    const answer = 'E492: comando desconhecido: zz';
    await pumpShell(tester);
    await openCommandLine(tester);
    await writeText(tester, 'zz');
    _messages(tester).showWhenFree('sem cópia', duration: _long);
    tester.takeAnnouncements();

    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pump();
    await tester.pump(Duration.zero);

    expect(tester.takeAnnouncements().map((said) => said.message), [answer]);
    await _expectFor(tester, answer, _usual);
    await _expectFor(tester, 'sem cópia', _long);
  });
}
