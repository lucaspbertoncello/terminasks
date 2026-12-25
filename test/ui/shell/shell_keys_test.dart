import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/shell/shell_keys.dart';
import 'package:terminasks/ui/tone/tone_button.dart';
import 'package:terminasks/ui/tone/tone_provider.dart';

import '../../support/input/has_focus.dart';
import '../../support/input/press_tab.dart';
import '../../support/input/press_tone_key.dart';
import '../../support/pump/pump_shell.dart';

const LogicalKeyboardKey _key = LogicalKeyboardKey.keyC;

void main() {
  testWidgets('c changes the tone and back, as soon as the app opens', (
    tester,
  ) async {
    await pumpShell(tester);
    await tester.pump();

    expect(await pressToneKey(tester), isTrue);
    expect(_toneOf(tester), Tone.light);

    expect(await pressToneKey(tester), isTrue);
    expect(_toneOf(tester), Tone.dark);
  });

  testWidgets('a capital C does nothing', (tester) async {
    await pumpShell(tester);

    expect(await tester.sendKeyEvent(_key, character: 'C'), isFalse);

    expect(_toneOf(tester), Tone.dark);
  });

  testWidgets('a key that the board does not know does nothing', (
    tester,
  ) async {
    await pumpShell(tester);

    final wasTaken = await tester.sendKeyEvent(
      LogicalKeyboardKey.keyZ,
      character: 'z',
    );

    expect(wasTaken, isFalse);
    expect(_toneOf(tester), Tone.dark);
  });

  testWidgets('a key of the board is taken also with no card for it', (
    tester,
  ) async {
    await pumpShell(tester);

    final wasTaken = await tester.sendKeyEvent(
      LogicalKeyboardKey.keyX,
      character: 'x',
    );

    expect(wasTaken, isTrue);
    expect(_toneOf(tester), Tone.dark);
  });

  for (final modifier in [
    LogicalKeyboardKey.controlLeft,
    LogicalKeyboardKey.altLeft,
    LogicalKeyboardKey.metaLeft,
  ]) {
    testWidgets('c with ${modifier.keyLabel} does nothing', (tester) async {
      await pumpShell(tester);

      await tester.sendKeyDownEvent(modifier);
      expect(await pressToneKey(tester), isFalse);
      await tester.sendKeyUpEvent(modifier);

      expect(_toneOf(tester), Tone.dark);
    });
  }

  testWidgets('holding c changes the tone only once', (tester) async {
    await pumpShell(tester);

    await tester.sendKeyDownEvent(_key, character: 'c');
    expect(_toneOf(tester), Tone.light);

    // One at a time: two changes would look like none.
    await tester.sendKeyRepeatEvent(_key, character: 'c');
    expect(_toneOf(tester), Tone.light);
    await tester.sendKeyRepeatEvent(_key, character: 'c');
    expect(_toneOf(tester), Tone.light);
    await tester.sendKeyUpEvent(_key);
    expect(_toneOf(tester), Tone.light);
  });

  testWidgets('inside a text field c is a letter, and outside it is the key '
      'again', (tester) async {
    final (:text, :focus) = await _pumpField(tester);
    focus.requestFocus();
    await tester.pump();

    expect(await pressToneKey(tester), isFalse);
    await tester.enterText(find.byType(EditableText), 'c');
    expect(_toneOf(tester), Tone.dark);
    expect(text.text, 'c');

    focus.unfocus();
    await tester.pump();

    expect(await pressToneKey(tester), isTrue);
    expect(_toneOf(tester), Tone.light);
    expect(text.text, 'c');
  });

  testWidgets('c is still the key after a click takes the focus off a button', (
    tester,
  ) async {
    await pumpShell(tester);
    final button = find.byType(ToneButton);
    // The whole board comes before it.
    for (var tabs = 0; tabs < 30 && !hasFocus(tester, button); tabs++) {
      await pressTab(tester);
    }
    expect(hasFocus(tester, button), isTrue);
    expect(await pressToneKey(tester), isTrue);
    expect(_toneOf(tester), Tone.light);

    await tester.tapAt(const Offset(960, 540), kind: PointerDeviceKind.mouse);
    await tester.pump();

    // The focus is not on the button anymore.
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    expect(_toneOf(tester), Tone.light);
    expect(await pressToneKey(tester), isTrue);
    expect(_toneOf(tester), Tone.dark);
  });
}

Tone _toneOf(WidgetTester tester) => tester.container().read(toneProvider);

/// Shows a text field inside the keys of the shell.
Future<({TextEditingController text, FocusNode focus})> _pumpField(
  WidgetTester tester,
) async {
  final text = TextEditingController();
  addTearDown(text.dispose);
  final focus = FocusNode();
  addTearDown(focus.dispose);
  const color = Color(0xFF000000);
  await pumpShell(
    tester,
    home: ShellKeys(
      child: EditableText(
        controller: text,
        focusNode: focus,
        style: const TextStyle(),
        cursorColor: color,
        backgroundCursorColor: color,
      ),
    ),
  );
  return (text: text, focus: focus);
}
