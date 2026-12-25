import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/notes/book/note_book.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/notes/list/notes_prompt.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';

import '../../../support/look/notes_scene.dart';
import '../../../support/pixels/capture_pixels.dart';
import '../../../support/pixels/style_of.dart';
import '../../../support/pump/pump_folder_naming.dart';
import '../../../support/pump/pump_notes_list.dart';

void main() {
  final scene = notesScene();
  final withoutLoose = NoteBook(
    folders: scene.book.folders,
    notes: [
      for (final folder in scene.book.folders) ...scene.book.notesOf(folder.id),
    ],
  );
  final onlyLoose = NoteBook(folders: const [], notes: scene.book.loose);

  for (final tone in Tone.values) {
    testWidgets('a part has its name and a line beside it, in ${tone.code}', (
      tester,
    ) async {
      await pumpNotesList(tester, tone: tone);

      expect(find.text('pastas'), findsOneWidget);
      expect(find.text('soltas'), findsOneWidget);
      expect(find.text('notas'), findsNothing);
      final label = styleOf(tester, 'pastas');
      expect(label?.fontSize, 13);
      expect(label?.color, clayPalette(tone).fg3);
      final section = tester.getRect(listPart('section:0'));
      expect(section, const Rect.fromLTWH(10, 14, 459, 30));
      final text = tester.getRect(find.text('pastas'));
      expect(text.left, section.left + 8);
      final photo = await capturePixels(tester);
      final line = clayPalette(tone).line;
      final row = section.top.toInt() + 15;
      // From 10 px after the name to 8 before the end.
      expect(photo.at(text.right.ceil() + 11, row), line);
      expect(photo.at(section.right.toInt() - 9, row), line);
      expect(photo.at(section.right.toInt() - 8, row), isNot(line));
      expect(photo.at(text.right.ceil() + 8, row), isNot(line));
      expect(photo.at(section.right.toInt() - 9, row - 1), isNot(line));
    });
  }

  testWidgets('with folders and no loose note there is only the part of the '
      'folders', (tester) async {
    await pumpNotesList(tester, book: withoutLoose);

    expect(find.text('pastas'), findsOneWidget);
    expect(find.text('soltas'), findsNothing);
    expect(find.text('notas'), findsNothing);
  });

  testWidgets('without folders the loose notes are just notes', (tester) async {
    await pumpNotesList(tester, book: onlyLoose);

    expect(find.text('notas'), findsOneWidget);
    expect(find.text('pastas'), findsNothing);
    expect(find.text('soltas'), findsNothing);
  });

  testWidgets('while the first folder is created, the loose notes are already '
      'apart from the folders', (tester) async {
    await pumpNotesList(tester, book: onlyLoose, prompt: const NamingFolder());

    expect(find.text('pastas'), findsOneWidget);
    expect(find.text('soltas'), findsOneWidget);
    expect(nameField, findsOneWidget);
    expect(find.text('notas'), findsNothing);
  });
}
