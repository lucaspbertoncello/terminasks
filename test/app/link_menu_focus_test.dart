import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/notes/text/note_box_area.dart';
import 'package:terminasks/ui/tone/tone_provider.dart';

import '../support/fakes/fake_clipboard.dart';
import '../support/input/click_on.dart';
import '../support/input/has_focus.dart';
import '../support/input/press_and_go.dart';
import '../support/input/press_character.dart';
import '../support/input/press_tab.dart';
import '../support/notes/notes_places.dart';
import '../support/platform/on_windows.dart';
import '../support/pump/pump_link_menu.dart';
import '../support/pump/pump_note_page.dart';
import '../support/pump/pump_note_reading.dart';
import '../support/pump/pump_note_text.dart';
import '../support/pump/pump_writing.dart';

const String _body =
    '[casa](https://a.b)\n[ ] caixa\n\n\n\n\n\n[rua](https://c.d)';

/// The menu of the link `casa`, opened by the keyboard.
Future<void> _openByKey(WidgetTester tester) async {
  await pumpNoteText(tester, _body);
  await pressTab(tester);
  await tester.sendKeyEvent(LogicalKeyboardKey.contextMenu);
  await tester.pumpAndSettle();
  expect(focusedLinkItem(), 'open');
}

final Finder _address = find.byKey(const ValueKey('destination'));

void main() {
  for (final (from, tabs, had) in [
    ('another link', 1, () => linkCalled('casa')),
    ('a box', 2, () => find.byType(NoteBoxArea)),
  ]) {
    for (final (name, close) in [
      ('Esc', (WidgetTester it) => it.sendKeyEvent(LogicalKeyboardKey.escape)),
      ('opening the link', (WidgetTester it) => pressCharacter(it, 'a')),
      ('copying the link', (WidgetTester it) => pressCharacter(it, 'c')),
    ]) {
      testWidgets('with the focus on $from, the right button on a link gives '
          'it the focus, which $name leaves there', (tester) async {
        FakeClipboard(tester);
        await pumpNoteText(tester, _body);
        for (var step = 0; step < tabs; step++) {
          await pressTab(tester);
        }
        expect(hasFocus(tester, had()), isTrue);

        await openLinkMenu(tester, letterPlace(7, 1));
        await close(tester);
        await tester.pumpAndSettle();

        expect(linkMenu, findsNothing);
        expect(hasFocus(tester, linkCalled('rua')), isTrue);
        // The next key is of the note.
        await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        await tester.pumpAndSettle();
        expect(noteTextPlace, findsNothing);
        await tester.pump(const Duration(seconds: 3));
      }, variant: onWindows);
    }
  }

  testWidgets('with the focus on the reading itself, as a note opens, the '
      'right button on a link gives it the focus', (tester) async {
    await pumpNoteText(tester, _body);
    expect(placeInFocus(tester), textPlace);

    await openLinkMenu(tester, letterPlace(7, 1));
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();

    expect(linkMenu, findsNothing);
    expect(hasFocus(tester, linkCalled('rua')), isTrue);
  }, variant: onWindows);

  testWidgets('the right button on a link half out of sight scrolls nothing '
      'and opens its menu', (tester) async {
    final position = await pumpNoteText(tester, longNote);
    position.jumpTo(26);
    await tester.pump();

    await pressAndGo(
      tester,
      tester.getRect(linkCalled('primeiro')).bottomCenter - const Offset(0, 3),
      buttons: kSecondaryButton,
    );
    await tester.pumpAndSettle();

    expect(position.pixels, 26);
    expect(focusedLinkItem(), 'open');
  }, variant: onWindows);

  testWidgets('a click on the address leaves the focus in the menu, whose '
      'letters still work', (tester) async {
    final clipboard = FakeClipboard(tester);
    await _openByKey(tester);
    final container = tester.container();

    await clickOn(tester, _address);
    await tester.pumpAndSettle();
    expect(focusedLinkItem(), 'open');
    await pressCharacter(tester, 'c');
    await tester.pumpAndSettle();

    expect(clipboard.text, 'https://a.b');
    expect(container.read(toneProvider), Tone.dark);
    expect(linkMenu, findsNothing);
    await tester.pump(const Duration(seconds: 2));
  }, variant: onWindows);

  testWidgets('a click on the border of the menu leaves the focus on the line '
      'that had it', (tester) async {
    await _openByKey(tester);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pump();

    await tester.tapAt(
      tester.getRect(linkMenu).centerLeft + const Offset(0.5, 0),
      kind: PointerDeviceKind.mouse,
    );
    await tester.pumpAndSettle();

    expect(linkMenu, findsOneWidget);
    expect(focusedLinkItem(), 'copy');
  }, variant: onWindows);

  testWidgets('a press on any other place of the menu, or on a line that is '
      'let go out of it, leaves the focus on the line that had it', (
    tester,
  ) async {
    await _openByKey(tester);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pump();

    final menu = tester.getRect(linkMenu);
    await tester.tapAt(
      menu.bottomLeft + const Offset(20, -3),
      kind: PointerDeviceKind.mouse,
    );
    await tester.pumpAndSettle();
    expect(focusedLinkItem(), 'copy');

    final mouse = await tester.startGesture(
      tester.getCenter(linkMenuItem('edit')),
      kind: PointerDeviceKind.mouse,
    );
    await mouse.moveTo(tester.getCenter(_address));
    await mouse.up();
    await tester.pumpAndSettle();
    expect(focusedLinkItem(), 'copy');
    expect(linkMenu, findsOneWidget);
  }, variant: onWindows);
}
