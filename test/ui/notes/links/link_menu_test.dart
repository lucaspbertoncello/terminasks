import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/input/click_on.dart';
import '../../../support/input/press_and_go.dart';
import '../../../support/input/press_character.dart';
import '../../../support/input/press_with_shift.dart';
import '../../../support/input/show_tooltip.dart';
import '../../../support/platform/on_windows.dart';
import '../../../support/pump/pump_link_menu.dart';

Future<void> _press(WidgetTester tester, LogicalKeyboardKey key) async {
  await tester.sendKeyEvent(key);
  await tester.pump();
}

void main() {
  testWidgets('the focus starts on the first line, and the arrows go around', (
    tester,
  ) async {
    final asked = await pumpLinkMenu(tester);
    expect(focusedLinkItem(), 'open');

    for (final (key, name) in [
      (LogicalKeyboardKey.arrowUp, 'edit'),
      (LogicalKeyboardKey.arrowDown, 'open'),
      (LogicalKeyboardKey.arrowDown, 'copy'),
      (LogicalKeyboardKey.arrowDown, 'edit'),
      (LogicalKeyboardKey.arrowDown, 'open'),
    ]) {
      await _press(tester, key);
      expect(focusedLinkItem(), name);
    }
    expect(asked, isEmpty);
  }, variant: onWindows);

  for (final (index, name) in linkMenuItems.indexed) {
    for (final (press, act) in [
      ('Enter', (WidgetTester it) => _press(it, LogicalKeyboardKey.enter)),
      ('Space', (WidgetTester it) => _press(it, LogicalKeyboardKey.space)),
      ('a click', (WidgetTester it) => clickOn(it, linkMenuItem(name))),
    ]) {
      testWidgets('$press on the line of $name asks for it', (tester) async {
        final asked = await pumpLinkMenu(tester);
        for (var step = 0; step < index; step++) {
          await _press(tester, LogicalKeyboardKey.arrowDown);
        }

        await act(tester);

        expect(asked, [name]);
      }, variant: onWindows);
    }
  }

  for (final (letter, name) in [('a', 'open'), ('c', 'copy'), ('e', 'edit')]) {
    testWidgets('$letter asks to $name, small or large, and once while it is '
        'held', (tester) async {
      final asked = await pumpLinkMenu(tester);

      expect(await pressCharacter(tester, letter), isTrue);
      await pressCharacter(tester, letter.toUpperCase());
      expect(asked, [name, name]);

      final key = keyOf(letter);
      await tester.sendKeyDownEvent(key, character: letter);
      expect(await tester.sendKeyRepeatEvent(key, character: letter), isTrue);
      await tester.sendKeyUpEvent(key);
      expect(asked, [name, name, name]);
    }, variant: onWindows);

    testWidgets('$letter with Ctrl, Alt or Cmd asks for nothing', (
      tester,
    ) async {
      final asked = await pumpLinkMenu(tester);

      for (final key in [
        LogicalKeyboardKey.controlLeft,
        LogicalKeyboardKey.altLeft,
        LogicalKeyboardKey.metaLeft,
      ]) {
        await holdingKey(tester, key, () async {
          await pressCharacter(tester, letter);
        });
      }
      expect(asked, isEmpty);

      await pressCharacter(tester, letter);
      expect(asked, [name]);
    }, variant: onWindows);
  }

  testWidgets('Tab and Shift+Tab ask to close it', (tester) async {
    final asked = await pumpLinkMenu(tester);

    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await pressWithShift(tester, LogicalKeyboardKey.tab);

    expect(asked, ['close', 'close']);
    expect(focusedLinkItem(), 'open');
  }, variant: onWindows);

  testWidgets('no other key goes on to who is around', (tester) async {
    final asked = await pumpLinkMenu(tester);

    for (final key in [
      LogicalKeyboardKey.arrowLeft,
      LogicalKeyboardKey.pageDown,
      LogicalKeyboardKey.keyN,
      LogicalKeyboardKey.digit1,
    ]) {
      expect(await tester.sendKeyEvent(key), isTrue, reason: key.keyLabel);
    }

    expect(asked, isEmpty);
    expect(focusedLinkItem(), 'open');
  }, variant: onWindows);

  testWidgets('it says where the link goes without what every address has, and '
      'the whole address to who stops the mouse on it', (tester) async {
    await pumpLinkMenu(tester);

    expect(find.text('example.com/a'), findsOneWidget);
    expect(find.text('https://www.example.com/a'), findsNothing);
    await showTooltip(tester, tester.getCenter(find.text('example.com/a')));
    expect(find.text('https://www.example.com/a'), findsOneWidget);
  }, variant: onWindows);

  testWidgets('a long address is cut, and the menu is no wider than 318 px '
      'inside its border', (tester) async {
    final address = 'example.com/${'a' * 80}';
    await pumpLinkMenu(tester, address: 'https://$address');

    final text = tester.widget<Text>(find.text(address));
    expect(text.overflow, TextOverflow.ellipsis);
    expect(tester.getSize(find.text(address)).height, 20);
    expect(tester.getSize(linkMenuItem('open')).width, 318 - 2 * 4);
  }, variant: onWindows);

  testWidgets('the screen reader hears a Link with three buttons', (
    tester,
  ) async {
    await pumpLinkMenu(tester);

    expect(find.bySemanticsLabel('Link'), findsOneWidget);
    for (final (name, label) in [
      ('open', 'abrir link'),
      ('copy', 'copiar link'),
      ('edit', 'editar link'),
    ]) {
      expect(
        tester.getSemantics(linkMenuItem(name)),
        isSemantics(label: label, isButton: true),
      );
    }
  }, variant: onWindows);
}
