import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/notes/book/note_book.dart';
import 'package:terminasks/ui/notes/list/notes_prompt.dart';
import 'package:terminasks/ui/notes/state/notes_panel_provider.dart';
import 'package:terminasks/ui/notes/state/notes_panel_state.dart';

import '../../../support/notes/notes_list_scene.dart';
import '../../../support/notes/scene_books.dart';

void main() {
  late StreamController<NoteBook> books;
  late ProviderContainer container;
  late NotesPanelNotifier panel;
  NotesPanelState state() => container.read(notesPanelProvider);

  setUp(() async {
    books = heldBook();
    container = ProviderContainer.test(
      retry: (_, _) => null,
      overrides: [bookFrom(books)],
    );
    container.listen(notesPanelProvider, (_, _) {});
    panel = container.read(notesPanelProvider.notifier);
    await pumpEventQueue();
  });

  test('the open note that leaves the book gives place to the list, and the '
      'rest stays', () async {
    panel
      ..toggleFolder('trip')
      ..openNote('gifts')
      ..ask(const AskingAboutOpenNote());

    books.add(sceneWithout('gifts'));
    await pumpEventQueue();

    expect(
      state(),
      const NotesPanelState(isOpen: true, foldedFolders: {'trip'}, openings: 1),
    );
  });

  test('with the panel closed too, and it stays closed', () async {
    panel
      ..openNote('gifts')
      ..close();

    books.add(sceneWithout('gifts'));
    await pumpEventQueue();

    expect(state(), const NotesPanelState(openings: 1));
  });

  test('another note that leaves changes nothing', () async {
    panel.openNote('gifts');

    books.add(sceneWithout('recipes'));
    await pumpEventQueue();

    expect(state().noteId, 'gifts');
  });

  test('a note that is still to come to the book stays', () async {
    panel.openNote('new');

    books.add(sceneWithout('recipes'));
    await pumpEventQueue();

    expect(state().noteId, 'new');
  });

  test('a book that cannot be read takes no note, and the next one that is '
      'read does', () async {
    panel.openNote('gifts');

    books.addError(StateError('unread'));
    await pumpEventQueue();
    expect(state().noteId, 'gifts');

    books.add(sceneWithout('gifts'));
    await pumpEventQueue();
    expect(state().noteId, isNull);
  });
}
