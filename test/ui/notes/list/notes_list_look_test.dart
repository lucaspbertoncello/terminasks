import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/notes/book/note_book.dart';
import 'package:terminasks/domain/settings/tone.dart';

import '../../../support/look/look_differences.dart';
import '../../../support/look/notes_scene.dart';
import '../../../support/pump/pump_notes_list.dart';

// Ours has a date, which cuts it before: it is checked by hand.
const String _cutByTheDate = 'note:recipes/name';

void main() {
  final scene = notesScene();
  final loose = NoteBook(folders: const [], notes: scene.book.loose);

  for (final tone in Tone.values) {
    for (final (state, book, folded) in [
      ('list', scene.book, <String>{}),
      ('listShut', scene.book, {'house'}),
      ('listEmpty', NoteBook.empty, <String>{}),
      ('listLoose', loose, <String>{}),
      ('listScrolled', scene.many, <String>{}),
    ]) {
      testWidgets('is as today in $state, in ${tone.code}', (tester) async {
        final look = await pumpNotesLook(
          tester,
          state,
          tone: tone,
          book: book,
          folded: folded,
        );

        final differences = await lookDifferences(
          tester,
          look,
          tone: tone,
          covers: (path) => isOfList(path) && path != _cutByTheDate,
        );

        expect(differences, isEmpty);
      });
    }
  }
}
