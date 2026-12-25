import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/notes/book/note_book.dart';
import 'package:terminasks/ui/notes/chip/notes_chip.dart';
import 'package:terminasks/ui/notes/list/folder_caret.dart';
import 'package:terminasks/ui/notes/list/notes_prompt.dart';

import '../../../support/input/has_focus.dart';
import '../../../support/platform/on_windows.dart';
import '../../../support/pump/pump_folder_naming.dart';
import '../../../support/pump/pump_notes_list.dart';

void main() {
  testWidgets('is born with the focus and the name selected', (tester) async {
    await pumpRenaming(tester);

    expect(hasFocus(tester, nameField), isTrue);
    expect(nameText(tester).text, 'casa');
    expect(
      nameText(tester).selection,
      const TextSelection(baseOffset: 0, extentOffset: 4),
    );
  }, variant: onWindows);

  testWidgets('stands alone with the drawing in the row of the folder', (
    tester,
  ) async {
    await pumpRenaming(tester);

    final row = listPart('folder:house', 'row');
    Finder inRow(String key) =>
        find.descendant(of: row, matching: listPart(key));
    expect(inRow('icon'), findsOneWidget);
    expect(tester.getRect(inRow('icon')).left, tester.getRect(row).left + 26);
    for (final key in ['caret', 'name', 'side']) {
      expect(inRow(key), findsNothing, reason: key);
    }
    expect(find.byType(NotesChip), findsNothing);
    expect(find.byType(FolderCaret), findsNWidgets(2));
    expect(listPart('note:moving'), findsOneWidget);
  });

  testWidgets('a shut folder being renamed does not show its notes', (
    tester,
  ) async {
    await pumpRenaming(tester, folded: {'house'});

    expect(nameField, findsOneWidget);
    expect(listPart('note:moving'), findsNothing);
  });

  testWidgets('a new folder has an empty field, with a hint and a name for '
      'the screen reader', (tester) async {
    await pumpNotesList(tester, prompt: const NamingFolder());
    await tester.pumpAndSettle();

    expect(nameText(tester).text, isEmpty);
    expect(find.text('nome da pasta'), findsOneWidget);
    expect(hasFocus(tester, nameField), isTrue);
    expect(tester.getSemantics(nameField).label, contains('Nome da pasta'));
    expect(listPart('fresh'), findsOneWidget);
    expect(tester.getSize(listPart('field')), const Size(401, 28));
  });

  testWidgets('the first folder of an empty book has its part and its field, '
      'and no other words', (tester) async {
    await pumpNotesList(
      tester,
      book: NoteBook.empty,
      prompt: const NamingFolder(),
    );

    expect(find.text('pastas'), findsOneWidget);
    expect(nameField, findsOneWidget);
    expect(listPart('empty'), findsNothing);
    expect(find.text('notas'), findsNothing);
    expect(find.text('soltas'), findsNothing);
  });

  testWidgets('what was written stays when the list is shown again', (
    tester,
  ) async {
    await pumpRenaming(tester);
    await tester.enterText(nameField, 'sítio');

    await pumpNotesList(tester, prompt: const NamingFolder(id: 'house'));

    expect(nameText(tester).text, 'sítio');
  });

  testWidgets('its box fills whole pixels at 1.25', (tester) async {
    await pumpNotesList(
      tester,
      prompt: const NamingFolder(id: 'house'),
      pixelRatio: 1.25,
    );

    final box = tester.getRect(listPart('field'));
    for (final side in [box.left, box.top, box.right, box.bottom]) {
      expect(
        side * 1.25,
        moreOrLessEquals((side * 1.25).roundToDouble(), epsilon: 0.02),
      );
    }
  });
}
