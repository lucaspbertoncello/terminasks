import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/notes/book/note_book.dart';
import 'package:terminasks/domain/notes/book/note_folder.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/notes/chip/notes_chip.dart';
import 'package:terminasks/ui/notes/chip/notes_question.dart';
import 'package:terminasks/ui/notes/list/notes_prompt.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';

import '../../../support/fakes/fake_notes_list_actions.dart';
import '../../../support/input/add_mouse.dart';
import '../../../support/look/notes_scene.dart';
import '../../../support/pixels/ground_of.dart';
import '../../../support/pump/pump_notes_list.dart';

Finder _keyed(String key) => find.byKey(ValueKey(key));

Finder _in(String owner, String key) {
  return find.descendant(of: _keyed(owner), matching: _keyed(key));
}

void main() {
  final colors = clayPalette(Tone.dark);
  final scene = notesScene();
  final oneInTheHouse = NoteBook(
    folders: scene.book.folders,
    notes: [
      for (final folder in scene.book.folders)
        ...scene.book.notesOf(folder.id).where((note) => note.id != 'paint'),
    ],
  );

  testWidgets('a note is asked about in its own row', (tester) async {
    final actions = FakeNotesListActions();
    await pumpNotesList(
      tester,
      prompt: const AskingAboutNote('paint'),
      actions: actions,
    );

    expect(find.byType(NotesQuestion), findsOneWidget);
    expect(find.text('excluir a nota?'), findsOneWidget);
    expect(_in('note:paint', 'side'), findsNothing);
    expect(_in('note:moving', 'side'), findsOneWidget);
    expect(groundOf(tester, _keyed('note:paint')), colors.bg3);
    final name = tester.renderObject<RenderParagraph>(
      find.text('tintas da sala'),
    );
    expect(name.didExceedMaxLines, isTrue);

    await tester.tap(find.text('excluir'), kind: PointerDeviceKind.mouse);
    await tester.tap(find.text('manter'), kind: PointerDeviceKind.mouse);
    expect(actions.calls, ['deleteNote paint', 'ask nothing']);
  });

  testWidgets('an empty folder is asked about in its own row', (tester) async {
    final actions = FakeNotesListActions();
    await pumpNotesList(
      tester,
      prompt: const AskingAboutFolder('archive'),
      actions: actions,
    );

    expect(find.text('excluir a pasta?'), findsOneWidget);
    expect(tester.getSize(_in('folder:archive', 'row')).height, 34);

    await tester.tap(find.text('excluir'), kind: PointerDeviceKind.mouse);
    await tester.tap(find.text('manter'), kind: PointerDeviceKind.mouse);
    expect(actions.calls, ['deleteFolder archive', 'ask nothing']);
  });

  testWidgets('a row that asks shows no other button under the mouse', (
    tester,
  ) async {
    await pumpNotesList(tester, prompt: const AskingAboutFolder('house'));
    final mouse = await addMouse(tester);
    await mouse.moveTo(tester.getCenter(find.text('casa')));
    await tester.pumpAndSettle();

    expect(find.byType(NotesChip), findsNWidgets(2));
    expect(
      find.descendant(of: _in('folder:house', 'row'), matching: _keyed('side')),
      findsNothing,
    );
  });

  for (final (notes, question) in [
    (1, 'excluir a pasta? a nota vai para a raiz.'),
    (2, 'excluir a pasta? as 2 notas vão para a raiz.'),
  ]) {
    testWidgets('a folder with $notes notes is asked about below its name', (
      tester,
    ) async {
      final actions = FakeNotesListActions();
      await pumpNotesList(
        tester,
        book: notes == 1 ? oneInTheHouse : scene.book,
        prompt: const AskingAboutFolder('house'),
        actions: actions,
      );

      final row = tester.getRect(_in('folder:house', 'row'));
      expect(row.height, 86);
      expect(groundOf(tester, _in('folder:house', 'row')), colors.bg3);
      final text = tester.getRect(find.text(question));
      final name = tester.getRect(find.text('casa'));
      expect(text.left, name.left);
      expect(text.top, greaterThanOrEqualTo(name.bottom));
      // Two lines of the small text.
      expect(text.height, 40);
      final confirm = tester.getRect(_keyed('confirm'));
      final keep = tester.getRect(_keyed('keep'));
      expect(keep.right, row.right - 6);
      expect(confirm.right, keep.left - 6);
      // The box of the text has a whole width, which the paragraph may pass by
      // half a pixel.
      expect(confirm.left, greaterThanOrEqualTo(text.right + 5.5));
      expect(keep.bottom, lessThan(row.bottom));
      expect(tester.takeException(), isNull);
      expect(tester.getRect(_keyed('note:moving')).top, row.bottom);

      await tester.tap(find.text('excluir'), kind: PointerDeviceKind.mouse);
      expect(actions.calls, ['deleteFolder house']);
    });
  }

  testWidgets('the folder that asks fills whole pixels at 1.25', (
    tester,
  ) async {
    await pumpNotesList(
      tester,
      prompt: const AskingAboutFolder('house'),
      pixelRatio: 1.25,
    );

    for (final key in ['confirm', 'keep']) {
      final box = tester.getRect(_keyed(key));
      for (final side in [box.left, box.top, box.right, box.bottom]) {
        expect(
          side * 1.25,
          moreOrLessEquals((side * 1.25).roundToDouble(), epsilon: 0.02),
          reason: key,
        );
      }
    }
  });

  testWidgets('the long name of a folder is cut with an ellipsis, before its '
      'count and its buttons', (tester) async {
    final long = 'papéis da casa ' * 4;
    final book = NoteBook(
      folders: [NoteFolder(id: 'long', name: long, createdAt: scene.now)],
      notes: const [],
    );
    await pumpNotesList(tester, book: book);
    double nameEnd() => tester.getRect(_in('folder:long', 'name')).right;
    void expectCut() {
      expect(
        tester.widget<Text>(find.text(long)).overflow,
        TextOverflow.ellipsis,
      );
      final name = tester.renderObject<RenderParagraph>(find.text(long));
      expect(name.didExceedMaxLines, isTrue);
    }

    expectCut();
    expect(nameEnd(), lessThanOrEqualTo(tester.getRect(_keyed('side')).left));

    final mouse = await addMouse(tester);
    await mouse.moveTo(tester.getCenter(find.text(long)));
    await tester.pumpAndSettle();

    expectCut();
    final first = tester.getRect(_keyed('action:newNote'));
    expect(nameEnd(), lessThanOrEqualTo(first.left));
  });

  testWidgets('the name of the long note is cut before its date', (
    tester,
  ) async {
    await pumpNotesList(tester);

    const long = 'receitas da ceia, com a conta de quantas pessoas vêm';
    final name = tester.getRect(_in('note:recipes', 'name'));
    final date = tester.getRect(_in('note:recipes', 'side'));
    expect(name.right, lessThanOrEqualTo(date.left - 10));
    expect(name.right, greaterThan(date.left - 20));
    expect(
      tester.renderObject<RenderParagraph>(find.text(long)).didExceedMaxLines,
      isTrue,
    );
  });
}
