import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/notes/notice/note_notices.dart';
import 'package:terminasks/ui/notes/state/notes_panel_provider.dart';

import '../support/notes/notes_list_scene.dart';
import '../support/notes/notes_places.dart';
import '../support/platform/on_windows.dart';
import '../support/pump/pump_notes.dart';

final Finder _back = find.byKey(const ValueKey('back'));

void main() {
  testWidgets('the open note stays, with the focus where it is, when the notes '
      'cannot be read again; one Esc goes back to the list, and another closes '
      'the panel', (tester) async {
    final books = heldBook();
    final container = await pumpNotes(tester, overrides: [bookFrom(books)]);
    container.read(notesPanelProvider.notifier).openNote('gifts');
    await tester.pump();
    await tabTo(tester, closePlace);

    books.addError(StateError('unread'));
    await tester.pump();
    await tester.pump();
    expect(_back, findsOneWidget);
    expect(find.text(notesReadFailureText), findsNothing);
    expect(placeInFocus(tester), closePlace);

    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pump();
    expect(_back, findsNothing);
    expect(find.text(notesReadFailureText), findsOneWidget);

    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pump();
    expect(notesPanel, findsNothing);
  }, variant: onWindows);
}
