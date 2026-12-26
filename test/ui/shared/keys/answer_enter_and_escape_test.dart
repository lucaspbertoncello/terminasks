import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/shared/keys/answer_enter_and_escape.dart';
import 'package:terminasks/ui/shared/keys/hear_keys.dart';

import '../../../support/pump/pump_themed.dart';

/// Shows what has the focus and answers the two keys, and returns what it did.
Future<List<String>> _pump(WidgetTester tester) async {
  final calls = <String>[];
  await pumpThemed(
    tester,
    HearKeys(
      onKey: (event) => answerEnterAndEscape(
        event,
        onEnter: () => calls.add('enter'),
        onEscape: () => calls.add('escape'),
      ),
      child: const Focus(autofocus: true, child: SizedBox()),
    ),
  );
  await tester.pump();
  return calls;
}

void main() {
  for (final (key, call) in [
    (LogicalKeyboardKey.enter, 'enter'),
    (LogicalKeyboardKey.numpadEnter, 'enter'),
    (LogicalKeyboardKey.escape, 'escape'),
  ]) {
    testWidgets('${key.keyLabel} calls $call once, as it is pressed, and is '
        'used while it is held', (tester) async {
      final calls = await _pump(tester);

      expect(await tester.sendKeyDownEvent(key), isTrue);
      expect(calls, [call]);
      expect(await tester.sendKeyRepeatEvent(key), isTrue);
      expect(await tester.sendKeyUpEvent(key), isFalse);

      expect(calls, [call]);
    });
  }

  testWidgets('any other key goes on', (tester) async {
    final calls = await _pump(tester);

    expect(await tester.sendKeyEvent(LogicalKeyboardKey.keyA), isFalse);

    expect(calls, isEmpty);
  });
}
