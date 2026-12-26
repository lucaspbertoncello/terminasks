import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/board/command/command_text_provider.dart';

import '../../../support/fakes/fake_clipboard.dart';
import '../../../support/input/click_on.dart';
import '../../../support/input/has_focus.dart';
import '../../../support/input/press_with_control.dart';
import '../../../support/platform/on_windows.dart';
import '../../../support/pump/pump_command_line.dart';
import '../../../support/pump/pump_layers.dart';

const LogicalKeyboardKey _enter = LogicalKeyboardKey.enter;

/// Writes [text] in place of what is in the line.
Future<void> _write(WidgetTester tester, String text) async {
  await writeText(tester, text);
  await tester.pump();
}

void main() {
  testWidgets('it opens empty, with the focus and every command below no text '
      'of its own', (tester) async {
    await pumpCommandLine(tester);

    expect(hasFocus(tester, commandLine), isTrue);
    expect(commandText(tester).text, isEmpty);
    expect(
      find.descendant(of: commandLine, matching: find.byType(Text)),
      findsOne,
      reason: 'only the prompt is written',
    );
    expect(hintNames(tester), hasLength(13));
    expect(find.semantics.byLabel('Comando'), findsOne);
  }, variant: onWindows);

  for (final text in ['nova Regar as plantas', '', '   ']) {
    testWidgets('Enter over "$text" closes it, gives the focus back to the '
        'card and only then runs it', (tester) async {
      final log = await pumpCommandLine(tester);
      await _write(tester, text);

      await tester.sendKeyEvent(_enter);
      await tester.pump();

      expect(log, [(text: text, isOpen: false, isOnCard: true)]);
      expect(commandLine, findsNothing);
      expect(hintsBox, findsNothing);
      expect(isOnCard(tester), isTrue);
    }, variant: onWindows);
  }

  testWidgets('a held Enter runs it once', (tester) async {
    final log = await pumpCommandLine(tester);
    await _write(tester, 'hoje');

    await tester.sendKeyDownEvent(_enter);
    await tester.sendKeyRepeatEvent(_enter);
    await tester.pump();
    await tester.sendKeyRepeatEvent(_enter);
    await tester.sendKeyUpEvent(_enter);

    expect(log, hasLength(1));
  }, variant: onWindows);

  testWidgets('Esc closes it, gives the focus back to the card and runs '
      'nothing', (tester) async {
    final log = await pumpCommandLine(tester);
    await _write(tester, 'hoje');

    expect(await tester.sendKeyEvent(LogicalKeyboardKey.escape), isTrue);
    await tester.pump();

    expect(commandLine, findsNothing);
    expect(isOnCard(tester), isTrue);
    expect(log, isEmpty);
  }, variant: onWindows);

  testWidgets('a click elsewhere closes it, leaves the focus where it went and '
      'runs nothing', (tester) async {
    final log = await pumpCommandLine(tester);
    await _write(tester, 'hoje');

    await tester.tapAt(const Offset(900, 200), kind: PointerDeviceKind.mouse);
    await tester.pump();

    expect(commandLine, findsNothing);
    expect(isOnCard(tester), isFalse);
    expect(log, isEmpty);
  }, variant: onWindows);

  testWidgets('a click on any part of it keeps it open', (tester) async {
    await pumpCommandLine(tester);
    final line = tester.getRect(commandLine);
    expect(hasFocus(tester, commandLine), isTrue);

    for (final place in [
      line.topLeft + const Offset(3, 13),
      line.topCenter + const Offset(0, 1),
      line.bottomRight - const Offset(2, 2),
    ]) {
      await tester.tapAt(place, kind: PointerDeviceKind.mouse);
      await tester.pump(kDoubleTapTimeout);
      expect(hasFocus(tester, commandLine), isTrue, reason: '$place');
    }
  }, variant: onWindows);

  testWidgets('opened again, it is empty', (tester) async {
    await pumpCommandLine(tester);
    await _write(tester, 'fonte pl');
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pump();

    await openCommandLine(tester);

    expect(commandText(tester).text, isEmpty);
    expect(hintNames(tester), hasLength(13));
    expect(hasFocus(tester, commandLine), isTrue);
  }, variant: onWindows);

  testWidgets('what is pasted comes in one line, and the suggestions follow '
      'it', (tester) async {
    FakeClipboard(tester, 'fonte\r\npl\r\n');
    await pumpCommandLine(tester);

    await pressWithControl(tester, LogicalKeyboardKey.keyV);
    await tester.pump();

    expect(commandText(tester).text, 'fonte pl');
    expect(hintNames(tester), ['fonte plex']);
    expect(tester.container().read(commandTextProvider), 'fonte pl');
  }, variant: onWindows);

  testWidgets('a long text scrolls inside of it', (tester) async {
    await pumpCommandLine(tester);
    final before = tester.getRect(commandLine);

    await _write(tester, 'nova ${'palavra ' * 40}');
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(tester.getRect(commandLine), before);
    expectCursorInSight(tester);
    await clickOn(tester, commandEditable);
    await tester.pump();
    expect(hasFocus(tester, commandLine), isTrue);
  }, variant: onWindows);
}
