import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/shared/keys/hear_keys.dart';

import '../../../support/pump/pump_themed.dart';

void main() {
  testWidgets('hears the keys of what is inside, takes the ones it uses and '
      'never has the focus', (tester) async {
    final heard = <LogicalKeyboardKey>[];
    final around = <LogicalKeyboardKey>[];
    final focus = FocusNode();
    addTearDown(focus.dispose);
    await pumpThemed(
      tester,
      HearKeys(
        onKey: (event) {
          around.add(event.logicalKey);
          return KeyEventResult.ignored;
        },
        child: HearKeys(
          onKey: (event) {
            heard.add(event.logicalKey);
            return event.logicalKey == LogicalKeyboardKey.keyA
                ? KeyEventResult.handled
                : KeyEventResult.ignored;
          },
          child: Focus(focusNode: focus, child: const SizedBox()),
        ),
      ),
    );

    await tester.sendKeyDownEvent(LogicalKeyboardKey.keyB);
    expect(heard, isEmpty);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.keyB);

    focus.requestFocus();
    await tester.pump();
    await tester.sendKeyDownEvent(LogicalKeyboardKey.keyA);
    await tester.sendKeyDownEvent(LogicalKeyboardKey.keyB);

    expect(heard, [LogicalKeyboardKey.keyA, LogicalKeyboardKey.keyB]);
    expect(around, [LogicalKeyboardKey.keyB]);
    expect(focus.hasPrimaryFocus, isTrue);
  });
}
