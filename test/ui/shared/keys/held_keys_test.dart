import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/shared/keys/hear_keys.dart';
import 'package:terminasks/ui/shared/keys/held_keys.dart';

/// Shows something with the focus that writes down each key that reaches it.
Future<List<String>> _pumpHearing(WidgetTester tester) async {
  final heard = <String>[];
  await tester.pumpWidget(
    HearKeys(
      onKey: (event) {
        heard.add('${event.runtimeType} ${event.logicalKey.keyLabel}');
        return KeyEventResult.ignored;
      },
      child: const Focus(autofocus: true, child: SizedBox()),
    ),
  );
  await tester.pump();
  return heard;
}

void main() {
  testWidgets('a key that was down repeats for nobody until it is let go', (
    tester,
  ) async {
    final heard = await _pumpHearing(tester);
    final held = HeldKeys();
    addTearDown(held.dispose);
    const a = LogicalKeyboardKey.keyA;

    await tester.sendKeyDownEvent(a);
    held.keep();
    heard.clear();
    expect(await tester.sendKeyRepeatEvent(a), isTrue);
    expect(heard, isEmpty);
    // Another key is of who has the focus.
    await tester.sendKeyEvent(LogicalKeyboardKey.keyB);
    expect(heard, ['KeyDownEvent B', 'KeyUpEvent B']);
    expect(await tester.sendKeyRepeatEvent(a), isTrue);

    await tester.sendKeyUpEvent(a);
    heard.clear();
    await tester.sendKeyDownEvent(a);
    await tester.sendKeyRepeatEvent(a);
    await tester.sendKeyUpEvent(a);
    expect(heard, ['KeyDownEvent A', 'KeyRepeatEvent A', 'KeyUpEvent A']);
  });

  testWidgets('it keeps nothing after it is disposed of', (tester) async {
    final heard = await _pumpHearing(tester);
    await tester.sendKeyDownEvent(LogicalKeyboardKey.keyA);
    HeldKeys()
      ..keep()
      ..dispose();
    heard.clear();

    await tester.sendKeyRepeatEvent(LogicalKeyboardKey.keyA);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.keyA);

    expect(heard, ['KeyRepeatEvent A', 'KeyUpEvent A']);
  });
}
