import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/database/sample_rows.dart';
import '../support/fakes/fake_clipboard.dart';
import '../support/input/click_on.dart';
import '../support/input/press_with_control.dart';
import '../support/input/write_in_note.dart';
import '../support/notes/notes_list_scene.dart';
import '../support/platform/on_windows.dart';
import '../support/pump/pump_link_menu.dart';
import '../support/pump/pump_note_text.dart';
import '../support/pump/pump_writing.dart';

const String _a = 'https://a.example.com/x';
const String _b = 'https://b.example.com';
const String _body = '[casa]($_a) e [rua]($_b)';

/// What is selected in the field.
String _selected(WidgetTester tester) {
  final text = noteFieldText(tester);
  return text.selection.textInside(text.text);
}

/// Asks to change the second link of [_body].
Future<void> _edit(WidgetTester tester, {required bool isWriting}) async {
  await openLinkMenu(tester, letterPlace(0, isWriting ? 11 : 8));
  await clickOn(tester, linkMenuItem('edit'));
  await tester.pumpAndSettle();
}

void main() {
  for (final isWriting in [false, true]) {
    final name = isWriting ? 'written' : 'read';

    testWidgets('in a note that is $name, changing a link goes to its address, '
        'out in sight and selected', (tester) async {
      await (isWriting ? pumpWriting : pumpNoteText)(tester, _body);

      await _edit(tester, isWriting: isWriting);

      expect(linkMenu, findsNothing);
      expect(isInField(tester), isTrue);
      expect(shownInNote(tester), '[casa]↗ e [rua]($_b)');
      expect(_selected(tester), _b);
    }, variant: onWindows);

    testWidgets('what is typed takes the place of the address of a note that '
        'was $name', (tester) async {
      await (isWriting ? pumpWriting : pumpNoteText)(tester, _body);
      await _edit(tester, isWriting: isWriting);

      await typeInNote(tester, 'https://c.example.com');
      expect(shownInNote(tester), '[casa]↗ e [rua](https://c.example.com)');
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await letSave(tester);

      expect(noteField, findsNothing);
      expect(
        await savedBody(tester),
        '[casa]($_a) e [rua](https://c.example.com)',
      );
    }, variant: onWindows);
  }

  testWidgets('what is pasted takes its place too', (tester) async {
    FakeClipboard(tester, 'https://c.example.com');
    await pumpNoteText(tester, _body);
    await _edit(tester, isWriting: false);

    await pressWithControl(tester, LogicalKeyboardKey.keyV);
    await letSave(tester);

    expect(
      await savedBody(tester),
      '[casa]($_a) e [rua](https://c.example.com)',
    );
  }, variant: onWindows);

  testWidgets(
    'only taking the caret out leaves the address in sight; the first '
    'letter out of the link puts it away',
    (tester) async {
      await pumpNoteText(tester, _body);
      await _edit(tester, isWriting: false);

      await tester.sendKeyEvent(LogicalKeyboardKey.home);
      await tester.pump();
      expect(shownInNote(tester), '[casa]↗ e [rua]($_b)');
      await typeInNote(tester, 'x');

      expect(shownInNote(tester), 'x[casa]↗ e [rua]↗');
      await letSave(tester);
      expect(await savedBody(tester), 'x$_body');
    },
    variant: onWindows,
  );

  testWidgets('leaving with nothing changed saves nothing', (tester) async {
    List<SampleRow>? before;
    await pumpNoteText(tester, _body);
    before = await savedRows(tester, 'notes');
    await _edit(tester, isWriting: false);
    expect(find.textContaining('editando'), findsNothing);

    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await letSave(tester);

    expect(noteField, findsNothing);
    expect(noteFieldText(tester).body, _body);
    expect(shownInNote(tester), '[casa]↗ e [rua]↗');
    expect(await savedRows(tester, 'notes'), before);
    expect(find.textContaining('salvo'), findsNothing);
  }, variant: onWindows);

  testWidgets('a change that is undone before it is saved is saved as it was '
      'left', (tester) async {
    await pumpWriting(tester, _body);
    await waitInNote(tester);
    await typeInNote(tester, 'x');
    await waitInNote(tester);

    await undoInNote(tester);
    await letSave(tester);

    expect(await savedBody(tester), _body);
  }, variant: onWindows);

  testWidgets('Ctrl+Z puts the address away again', (tester) async {
    await pumpWriting(tester, _body);
    await waitInNote(tester);
    await _edit(tester, isWriting: true);
    await waitInNote(tester);

    await undoInNote(tester);

    expect(shownInNote(tester), '[casa]↗ e [rua]↗');
    expect(isInField(tester), isTrue);
  }, variant: onWindows);
}
