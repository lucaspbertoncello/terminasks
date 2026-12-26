import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/notes/focus/notes_place.dart';
import 'package:terminasks/ui/notes/state/notes_panel_provider.dart';
import 'package:terminasks/ui/sound/app_sound.dart';

import '../../support/notes/notes_list_scene.dart';
import '../../support/notes/notes_places.dart';
import '../../support/notes/notes_rename_scene.dart';
import '../../support/platform/on_windows.dart';
import '../../support/pump/pump_cards.dart';
import '../../support/pump/pump_layers.dart';
import '../../support/pump/pump_note_links.dart';
import '../../support/pump/pump_notes.dart';
import '../../support/pump/pump_notes_list.dart';
import '../../support/pump/pump_open_note.dart';
import '../../support/pump/pump_task_form.dart';
import '../../support/sound/moment_acts.dart';
import '../../support/sound/recorded_sounds.dart';
import '../../support/sound/steps/note_steps.dart';
import '../../support/sound/test_moments.dart';

const AppSound _open = AppSound.open;
const AppSound _close = AppSound.close;

final MomentAct _enter = pressKey(LogicalKeyboardKey.enter);

void main() {
  testMomentsInARow('notes', noteListStepsInARow);
  testMomentsInARow('notes', notePageStepsInARow);

  // What was not measured.
  late RecordedSounds sounds;

  setUp(() => sounds = RecordedSounds());

  testWidgets('abrir a nota gives the form up and opens the panel, or only '
      'gives the form up when the panel is open', (tester) async {
    await openToday(tester, sounds);
    Future<void> openForm(WidgetTester tester) => openTask(tester, 'dinner');
    final openNote = click(formPart('openNote'));

    expect(await heardOn(tester, sounds, openNote, before: openForm), [
      _close,
      _open,
    ]);
    expect(titleOfNote, findsOneWidget);

    expect(await heardOn(tester, sounds, openNote, before: openForm), [_close]);
    expect(titleOfNote, findsOneWidget);
  }, variant: onWindows);

  testWidgets('the note of a card is heard only when it opens the panel', (
    tester,
  ) async {
    await openToday(tester, sounds);
    String? shown() => tester.container().read(notesPanelProvider).noteId;

    expect(await heardOn(tester, sounds, click(noteLinkOf('dinner'))), [_open]);
    expect(shown(), 'moving');

    expect(await heardOn(tester, sounds, click(noteLinkOf('donate'))), isEmpty);
    expect(shown(), 'gifts');
  }, variant: onWindows);

  testWidgets('of the button of the notes only the panel is heard, also when '
      'it closes the question about a task', (tester) async {
    await openToday(tester, sounds);
    final choose = click(cardPart('budget', 'title'));

    // The question is there.
    expect(await heardOn(tester, sounds, press('d'), before: choose), [_open]);
    expect(await heardOn(tester, sounds, click(notesButton)), [_open]);
    expect(await heardOn(tester, sounds, click(notesButton)), [_close]);
  }, variant: onWindows);

  testWidgets('by the keyboard, a note that opens and Esc back to the list are '
      'heard as by the mouse, and Esc in the list closes the panel', (
    tester,
  ) async {
    await openToday(tester, sounds);
    Future<void> goToGifts(WidgetTester tester) {
      return tabTo(tester, (spot: NotesSpot.note, id: 'gifts'));
    }

    expect(
      await heardOn(
        tester,
        sounds,
        _enter,
        before: inOrder([press('b'), goToGifts]),
      ),
      [AppSound.navigate],
    );
    expect(titleOfNote, findsOneWidget);
    expect(await heardOn(tester, sounds, escapeKey), [AppSound.navigate]);
    expect(titleOfList, findsOneWidget);
    expect(await heardOn(tester, sounds, escapeKey), [_close]);
  }, variant: onWindows);

  testWidgets('a note created in a folded folder is only heard as created, '
      'though its folder and the note open', (tester) async {
    await openToday(tester, sounds);
    Future<void> goToNewNote(WidgetTester tester) {
      return tabTo(tester, (spot: NotesSpot.addNoteIn, id: 'house'));
    }

    expect(
      await heardOn(
        tester,
        sounds,
        click(folderName('house')),
        before: press('b'),
      ),
      [AppSound.tick],
    );
    expect(await heardOn(tester, sounds, _enter, before: goToNewNote), [
      AppSound.create,
    ]);

    expect(tester.container().read(notesPanelProvider).foldedFolders, isEmpty);
    expect(titleOfNote, findsOneWidget);
  }, variant: onWindows);

  testWidgets('a folder is heard as it is renamed and as it is deleted', (
    tester,
  ) async {
    await openToday(tester, sounds);
    Future<void> rename(WidgetTester tester) => writeNameOfHouse(tester, 'lar');
    Future<void> goToDelete(WidgetTester tester) {
      return tabTo(tester, (spot: NotesSpot.deleteFolder, id: 'house'));
    }

    expect(
      await heardOn(
        tester,
        sounds,
        _enter,
        before: inOrder([press('b'), rename]),
      ),
      [AppSound.save],
    );
    expect(await savedNameOfHouse(tester), 'lar');

    expect(await heardOn(tester, sounds, _enter, before: goToDelete), isEmpty);
    expect(
      await heardOn(tester, sounds, click(listPart('folder:house', 'confirm'))),
      [AppSound.delete],
    );
    expect(listPart('folder:house'), findsNothing);
  }, variant: onWindows);

  testWidgets('a note that the database refuses to create or to delete is '
      'only a failure', (tester) async {
    await openToday(tester, sounds);
    await press('b')(tester);
    await settleLayer(tester);
    await refuse(tester, 'notes');
    Future<void> ask(WidgetTester tester) async {
      await tabTo(tester, (spot: NotesSpot.deleteNote, id: 'gifts'));
      await _enter(tester);
    }

    expect(await heardOn(tester, sounds, click(panelButton('newNote'))), [
      AppSound.error,
    ]);
    expect(
      await heardOn(
        tester,
        sounds,
        click(listPart('note:gifts', 'confirm')),
        before: ask,
      ),
      [AppSound.error],
    );
    expect(listPart('note:gifts'), findsOneWidget);
  }, variant: onWindows);
}
