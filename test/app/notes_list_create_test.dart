import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/shared/new_id/new_id_provider.dart';
import 'package:terminasks/ui/notes/focus/notes_place.dart';
import 'package:terminasks/ui/notes/state/notes_panel_focus_provider.dart';

import '../support/notes/notes_list_scene.dart';
import '../support/notes/notes_places.dart';
import '../support/platform/on_windows.dart';
import '../support/pump/pump_layers.dart';
import '../support/pump/pump_notes.dart';
import '../support/pump/pump_notes_list.dart';

const NotesPlace _newFolder = (spot: NotesSpot.folder, id: 'new');
const NotesPlace _field = (spot: NotesSpot.folderName, id: null);

/// Opens the field of a new folder with the keyboard and writes [name] in it.
Future<void> _writeNewName(WidgetTester tester, String name) async {
  await tabTo(tester, addFolderPlace);
  await pressAndWait(tester, LogicalKeyboardKey.enter);
  await writeText(tester, name);
}

/// The names of the folders that are saved.
Future<List<Object?>> _savedNames(WidgetTester tester) async {
  final rows = await savedRows(tester, 'note_folders');
  return [for (final row in rows) row['name']];
}

void main() {
  testWidgets('Enter creates the folder, which gets the focus as the field '
      'closes', (tester) async {
    await pumpNotes(
      tester,
      overrides: [newIdProvider.overrideWithValue(() => 'new')],
    );
    await _writeNewName(tester, '  compras  ');

    await pressAndWait(tester, LogicalKeyboardKey.enter);

    expect(await _savedNames(tester), contains('compras'));
    expect(panelNameField, findsNothing);
    expect(listPart('folder:new'), findsOneWidget);
    expect(placeInFocus(tester), _newFolder);
  }, variant: onWindows);

  testWidgets('the field stays, with the focus, until the book brings the new '
      'folder', (tester) async {
    final books = heldBook();
    await pumpNotes(
      tester,
      overrides: [
        bookFrom(books),
        newIdProvider.overrideWithValue(() => 'new'),
      ],
    );
    await _writeNewName(tester, 'compras');

    await pressAndWait(tester, LogicalKeyboardKey.enter);
    expect(await _savedNames(tester), contains('compras'));
    expect(panelNameText(tester).text, 'compras');
    expect(placeInFocus(tester), _field);

    books.add(sceneWithFolder('new', 'compras'));
    await waitForWrite(tester);

    expect(panelNameField, findsNothing);
    expect(placeInFocus(tester), _newFolder);
  }, variant: onWindows);

  testWidgets('Enter again before the field closes, or held, creates one '
      'folder', (tester) async {
    final books = heldBook();
    await pumpNotes(tester, overrides: [bookFrom(books)]);
    await _writeNewName(tester, 'compras');

    await tester.sendKeyDownEvent(LogicalKeyboardKey.enter);
    await tester.sendKeyRepeatEvent(LogicalKeyboardKey.enter);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.enter);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await waitForWrite(tester);
    await pressAndWait(tester, LogicalKeyboardKey.enter);

    final names = await _savedNames(tester);
    expect(names.where((name) => name == 'compras'), hasLength(1));
  }, variant: onWindows);

  for (final name in ['', '    ']) {
    testWidgets('Enter on "$name" closes the field without a folder, and the '
        'focus goes back to + pasta', (tester) async {
      await pumpNotes(tester);
      await _writeNewName(tester, name);

      await pressAndWait(tester, LogicalKeyboardKey.enter);

      expect(panelNameField, findsNothing);
      expect(await _savedNames(tester), hasLength(3));
      expect(placeInFocus(tester), addFolderPlace);
    }, variant: onWindows);
  }

  testWidgets('a folder saved after the person went to the board closes the '
      'field and leaves the focus there', (tester) async {
    final books = heldBook();
    final container = await pumpNotes(
      tester,
      overrides: [
        bookFrom(books),
        newIdProvider.overrideWithValue(() => 'new'),
      ],
    );
    await _writeNewName(tester, 'compras');
    await pressAndWait(tester, LogicalKeyboardKey.enter);

    await tester.tapAt(const Offset(300, 950), kind: PointerDeviceKind.mouse);
    await tester.pump();
    expect(panelNameText(tester).text, 'compras');
    books.add(sceneWithFolder('new', 'compras'));
    await waitForWrite(tester);

    expect(panelNameField, findsNothing);
    expect(listPart('folder:new'), findsOneWidget);
    expect(container.read(notesPanelFocusProvider).hasFocus, isFalse);
  }, variant: onWindows);
}
