import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/notes/notes_repository_provider.dart';
import 'package:terminasks/domain/notes/new_note.dart';
import 'package:terminasks/ui/notes/state/saved_book_provider.dart';

import '../../../support/database/board_container.dart';

void main() {
  test(
    'the book is the one in the database, now and after each change',
    () async {
      final container = await boardContainer();
      final notes = container.read(notesRepositoryProvider);
      await notes.addFolder(id: 'f1', name: 'casa');
      final book = container.listen(savedBookProvider, (_, _) {});
      expect(book.read().isLoading, isTrue);

      await pumpEventQueue();
      expect(book.read().value?.folders.single.name, 'casa');
      expect(book.read().value?.hasNotes, isFalse);

      await notes.add(
        NewNote(id: 'n1', title: 'mudança'),
        folderId: 'f1',
      );
      await pumpEventQueue();
      expect(book.read().value?.notesOf('f1').single.title, 'mudança');
    },
  );
}
