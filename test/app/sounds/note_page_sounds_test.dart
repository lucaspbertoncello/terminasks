import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/notes/links/note_length.dart';
import 'package:terminasks/ui/notes/panel/note_save_status.dart';
import 'package:terminasks/ui/notes/state/note_writes_provider.dart';
import 'package:terminasks/ui/sound/app_sound.dart';

import '../../support/fakes/fake_link_opener.dart';
import '../../support/input/press_with_control.dart';
import '../../support/input/write_in_note.dart';
import '../../support/notes/notes_list_scene.dart';
import '../../support/platform/on_windows.dart';
import '../../support/pump/pump_note_links.dart';
import '../../support/pump/pump_note_page.dart';
import '../../support/pump/pump_note_reading.dart';
import '../../support/pump/pump_notes.dart';
import '../../support/pump/pump_open_note.dart';
import '../../support/pump/pump_writing.dart';
import '../../support/sound/moment_acts.dart';
import '../../support/sound/recorded_sounds.dart';
import '../../support/sound/steps/note_steps.dart';
import '../../support/sound/test_moments.dart';

// What today's app does in an open note and was not measured.
void main() {
  late RecordedSounds sounds;

  setUp(() => sounds = RecordedSounds());

  /// Shows the whole app with the note `moving` open.
  Future<void> pump(WidgetTester tester) async {
    await openToday(tester, sounds);
    await followNoteLink(tester, 'dinner');
  }

  NoteSaveStatus status(WidgetTester tester) =>
      tester.container().read(noteWritesProvider).status;

  testWidgets('the open note that is deleted is only heard as deleted, though '
      'the list comes back', (tester) async {
    await pump(tester);

    expect(
      await heardOn(
        tester,
        sounds,
        click(panelButton('confirm')),
        before: click(noteDelete),
      ),
      [AppSound.delete],
    );
    expect(titleOfList, findsOneWidget);
  }, variant: onWindows);

  testWidgets('a text that the database refuses is a single error for each '
      'change, and none as the panel closes and opens', (tester) async {
    await pump(tester);
    await refuse(tester, 'notes');
    Future<void> type(WidgetTester tester) => typeInNote(tester, 'ab');

    expect(await heardOn(tester, sounds, type, before: caretInNote('avisar')), [
      AppSound.error,
    ]);
    expect(status(tester), NoteSaveStatus.failed);
    expect(await heardOn(tester, sounds, type), [AppSound.error]);

    expect(await heardOn(tester, sounds, click(notesButton)), [AppSound.close]);
    expect(await heardOn(tester, sounds, click(notesButton)), [AppSound.open]);
    expect(status(tester), NoteSaveStatus.failed);
  }, variant: onWindows);

  testWidgets('a link is heard before the system answers, and again when it '
      'could not be opened', (tester) async {
    await pump(tester);
    final opener = tester.container().read(fakeLinkOpenerProvider);
    final open = click(linkCalled('elevador'));

    expect(await heardOn(tester, sounds, open), [AppSound.navigate]);
    opener.canOpen = false;
    expect(await heardOn(tester, sounds, open), [
      AppSound.navigate,
      AppSound.error,
    ]);
    expect(opener.opened, hasLength(2));
  }, variant: onWindows);

  testWidgets('in a note that is written, an item that becomes a box is heard, '
      'and a line with nothing to turn is not', (tester) async {
    await pump(tester);
    Future<void> turn(WidgetTester tester) =>
        pressWithControl(tester, LogicalKeyboardKey.enter);

    expect(await heardOn(tester, sounds, turn, before: caretInNote('caixa')), [
      AppSound.tick,
    ]);
    expect(noteFieldText(tester).text, contains('[ ] caixa da cozinha'));

    expect(
      await heardOn(tester, sounds, turn, before: caretInNote('texto')),
      isEmpty,
    );
    expect(isInField(tester), isTrue);
  }, variant: onWindows);

  testWidgets('an item that has no more room in the note to become a box is '
      'silent', (tester) async {
    await pump(tester);
    Future<void> turn(WidgetTester tester) =>
        pressWithControl(tester, LogicalKeyboardKey.enter);
    String body() => noteFieldText(tester).body;

    expect(await heardOn(tester, sounds, turn, before: caretInNote('caixa')), [
      AppSound.tick,
    ]);

    await caretInNote('texto')(tester);
    await insertInNote(tester, 'x' * maxNoteLength);
    final full = body();
    expect(full, hasLength(maxNoteLength));

    expect(
      await heardOn(tester, sounds, turn, before: caretInNote('copos')),
      isEmpty,
    );
    expect(body(), full);
    expect(isInField(tester), isTrue);
  }, variant: onWindows);

  testWidgets('what is typed is silent, also the address that puts itself '
      'away', (tester) async {
    await pump(tester);
    // The same field, in something that is heard.
    expect(
      await heardOn(
        tester,
        sounds,
        pasteInNote('https://casa.example.com/novo'),
        before: selectInNote('elevador'),
      ),
      [AppSound.save],
    );

    expect(
      await heardOn(
        tester,
        sounds,
        (tester) =>
            typeInNote(tester, '[obra](https://casa.example.com/obra) '),
        before: caretInNote('avisar'),
      ),
      isEmpty,
    );
    expect(shownInNote(tester), contains('[obra]↗ avisar'));
  }, variant: onWindows);

  testWidgets('an address that is pasted over a word that was no link is '
      'silent', (tester) async {
    await pump(tester);
    final paste = pasteInNote('https://casa.example.com/novo');

    expect(
      await heardOn(tester, sounds, paste, before: selectInNote('elevador')),
      [AppSound.save],
    );
    expect(
      await heardOn(tester, sounds, paste, before: selectInNote('porteiro')),
      isEmpty,
    );
    expect(shownInNote(tester), contains('[porteiro]↗'));
  }, variant: onWindows);
}
