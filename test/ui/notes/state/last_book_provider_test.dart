import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/notes/book/note_book.dart';
import 'package:terminasks/ui/notes/state/last_book_provider.dart';
import 'package:terminasks/ui/notes/state/note_book_provider.dart';
import 'package:terminasks/ui/notes/state/note_writes_provider.dart';

import '../../../support/notes/notes_list_scene.dart';

void main() {
  testWidgets('there is none until the first is read, and it stays, with what '
      'is written since, when the notes cannot be read again', (tester) async {
    final books = heldBook();
    final container = ProviderContainer.test(overrides: [bookFrom(books)]);
    final last = container.listen(lastBookProvider, (_, _) {});
    final shown = container.listen(noteBookProvider, (_, _) {});
    expect(last.read(), isNull);

    await tester.pump();
    expect(last.read()?.find('gifts')?.title, 'ideias de presente');
    expect(shown.read().value, last.read());

    books.addError(StateError('unread'));
    await tester.pump();
    expect(shown.read(), isA<AsyncError<NoteBook>>());
    expect(last.read()?.find('gifts')?.title, 'ideias de presente');

    container
        .read(noteWritesProvider.notifier)
        .change('gifts', title: 'vinhos');
    expect(last.read()?.find('gifts')?.title, 'vinhos');
  });
}
