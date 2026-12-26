import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fakes/fake_clipboard.dart';
import '../support/fakes/fake_link_opener.dart';
import '../support/input/click_on.dart';
import '../support/input/has_focus.dart';
import '../support/input/press_tab.dart';
import '../support/input/write_in_note.dart';
import '../support/platform/on_windows.dart';
import '../support/pump/pump_link_menu.dart';
import '../support/pump/pump_note_reading.dart';
import '../support/pump/pump_note_text.dart';
import '../support/pump/pump_writing.dart';

const String _address = 'https://www.example.com/a?b=c';
const String _body = 'ver [casa]($_address) e [ana](mailto:ana@example.com)';

/// The addresses that left the app.
List<String> _openedIn(WidgetTester tester) =>
    tester.container().read(fakeLinkOpenerProvider).opened;

/// Reads the last message, and lets it go.
Future<void> _expectMessage(WidgetTester tester, String text) async {
  await tester.pump();
  expect(find.text(text), findsOneWidget);
  await tester.pump(const Duration(seconds: 3));
}

void main() {
  for (final (name, open) in [
    ('a click', (WidgetTester it) => clickOn(it, linkCalled('ana'))),
    (
      'Enter',
      (WidgetTester it) async {
        await pressTab(it);
        await pressTab(it);
        await it.sendKeyEvent(LogicalKeyboardKey.enter);
      },
    ),
  ]) {
    testWidgets('$name on a link that is read opens it, and the note is still '
        'read', (tester) async {
      await pumpNoteText(tester, _body);

      await open(tester);
      await tester.pumpAndSettle();

      expect(_openedIn(tester), ['mailto:ana@example.com']);
      expect(noteField, findsNothing);
      expect(hasFocus(tester, linkCalled('ana')), isTrue);
    }, variant: onWindows);
  }

  testWidgets('a click on an arrow opens its link, and the note is still being '
      'written', (tester) async {
    await pumpWriting(tester, _body);
    expect(shownInNote(tester), 'ver [casa]↗ e [ana]↗');
    final caret = noteFieldText(tester).selection;

    await clickInText(tester, letterPlace(0, 10));

    expect(_openedIn(tester), [_address]);
    expect(isInField(tester), isTrue);
    expect(noteFieldText(tester).selection, caret);
  }, variant: onWindows);

  testWidgets('a link that the system could not open is told, and the note '
      'stays as it was', (tester) async {
    await pumpWriting(tester, _body);
    tester.container().read(fakeLinkOpenerProvider).canOpen = false;

    await clickInText(tester, letterPlace(0, 10));

    expect(isInField(tester), isTrue);
    await _expectMessage(tester, 'não deu para abrir o link');
  }, variant: onWindows);

  for (final (isWriting, column) in [(false, 5), (true, 6)]) {
    final name = isWriting ? 'written' : 'read';
    testWidgets(
      'the menu of a note that is $name opens the link and copies the '
      'whole address',
      (tester) async {
        final clipboard = FakeClipboard(tester);
        await (isWriting ? pumpWriting : pumpNoteText)(tester, _body);

        await openLinkMenu(tester, letterPlace(0, column));
        expect(find.text('example.com/a?b=c'), findsOneWidget);
        await clickOn(tester, linkMenuItem('open'));
        await tester.pumpAndSettle();
        expect(_openedIn(tester), [_address]);
        expect(linkMenu, findsNothing);
        expect(clipboard.text, isNull);

        await openLinkMenu(tester, letterPlace(0, column));
        await clickOn(tester, linkMenuItem('copy'));
        await _expectMessage(tester, 'link copiado');
        expect(clipboard.text, _address);
        expect(_openedIn(tester), [_address]);
        expect(isInField(tester), isWriting);
      },
      variant: onWindows,
    );
  }

  testWidgets('a clipboard that refuses the address is told', (tester) async {
    FakeClipboard(tester).isHeld = true;
    await pumpNoteText(tester, _body);
    await openLinkMenu(tester, letterPlace(0, 5));

    await clickOn(tester, linkMenuItem('copy'));

    await _expectMessage(tester, 'não deu para copiar o link');
  }, variant: onWindows);
}
