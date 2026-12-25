import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/notes/book/note_book.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';

import '../../../support/look/notes_scene.dart';
import '../../../support/pixels/capture_pixels.dart';
import '../../../support/pixels/style_of.dart';
import '../../../support/pump/pump_notes_list.dart';

void main() {
  final scene = notesScene();
  final colors = clayPalette(Tone.dark);
  for (final tone in Tone.values) {
    testWidgets('with nothing written it says how to begin, in ${tone.code}', (
      tester,
    ) async {
      await pumpNotesList(tester, book: NoteBook.empty, tone: tone);

      const said = 'nenhuma nota ainda.\ncrie a primeira com + nota.';
      final text = find.text(said, findRichText: true);
      expect(tester.getRect(text), const Rect.fromLTWH(20, 34, 439, 48));
      final spans = <(String, TextStyle)>[];
      final paragraph = tester.renderObject<RenderParagraph>(text);
      void read(InlineSpan span, TextStyle above) {
        final style = above.merge(span.style);
        if (span case TextSpan(:final text?)) {
          spans.add((text, style));
        }
        span.visitDirectChildren((child) {
          read(child, style);
          return true;
        });
      }

      read(paragraph.text, const TextStyle());
      final colors = clayPalette(tone);
      expect(
        [
          for (final (text, style) in spans)
            (text, style.fontSize, style.fontWeight, style.color),
        ],
        [
          (
            'nenhuma nota ainda.\ncrie a primeira com ',
            15.0,
            FontWeight.w400,
            colors.fg3,
          ),
          ('+ nota', 15.0, FontWeight.w600, colors.fg2),
          ('.', 15.0, FontWeight.w400, colors.fg3),
        ],
      );
    });
  }

  testWidgets('a folder without notes says so', (tester) async {
    await pumpNotesList(tester);

    final none = listPart('none');
    expect(none, findsOneWidget);
    expect(tester.getSize(none), const Size(432, 38));
    expect(styleOf(tester, 'vazia')?.color, colors.fg3);
    expect(styleOf(tester, 'vazia')?.fontSize, 13);
  });

  testWidgets('a shut folder shows neither its notes nor that it has none', (
    tester,
  ) async {
    await pumpNotesList(tester, folded: {'house', 'archive'});

    expect(listPart('note:moving'), findsNothing);
    expect(listPart('note:paint'), findsNothing);
    expect(listPart('none'), findsNothing);
    expect(listPart('note:route'), findsOneWidget);
    // The next folder touches it.
    expect(
      tester.getRect(listPart('folder:trip')).top,
      tester.getRect(listPart('folder:house')).bottom,
    );
  });

  testWidgets('a line goes down beside the notes of a folder', (tester) async {
    await pumpNotesList(tester);

    final row = tester.getRect(
      find.descendant(of: listPart('folder:house'), matching: listPart('row')),
    );
    final block = tester.getRect(listPart('folder:house'));
    final left = block.left.toInt() + 15;
    final photo = await capturePixels(tester);
    final top = row.bottom.toInt() + 2;
    final end = block.bottom.toInt() - 10;
    expect(photo.at(left, top), colors.line2);
    expect(photo.at(left, end - 1), colors.line2);
    expect(photo.at(left, top - 1), isNot(colors.line2));
    expect(photo.at(left, end), isNot(colors.line2));
    expect(photo.at(left - 1, top), isNot(colors.line2));
    expect(photo.at(left + 1, top), isNot(colors.line2));
  });

  testWidgets('a row does not take the state of the one that is gone', (
    tester,
  ) async {
    await pumpNotesList(tester);
    final node = Focus.of(tester.element(find.text('tintas da sala')));
    node.requestFocus();
    await tester.pumpAndSettle();

    await pumpNotesList(
      tester,
      book: NoteBook(
        folders: [
          for (final folder in scene.book.folders)
            if (folder.id != 'archive') folder,
        ],
        notes: [
          for (final folder in scene.book.folders)
            ...scene.book.notesOf(folder.id).where((n) => n.id != 'moving'),
          ...scene.book.loose,
        ],
      ),
    );
    await tester.pumpAndSettle();

    expect(FocusManager.instance.primaryFocus, node);
    expect(Focus.of(tester.element(find.text('tintas da sala'))), node);
  });

  testWidgets('the controller given scrolls the list', (tester) async {
    final controller = ScrollController();
    addTearDown(controller.dispose);
    await pumpNotesList(tester, book: scene.many, controller: controller);
    final before = tester.getRect(listPart('note:m1')).top;

    controller.jumpTo(40);
    await tester.pump();

    expect(tester.getRect(listPart('note:m1')).top, before - 40);
  });

  testWidgets('scrolled to its end, the list has 16 px below the last row', (
    tester,
  ) async {
    final controller = ScrollController();
    addTearDown(controller.dispose);
    await pumpNotesList(tester, book: scene.many, controller: controller);

    controller.jumpTo(controller.position.maxScrollExtent);
    await tester.pump();

    final last = listPart('note:${scene.many.loose.last.id}');
    expect(
      tester.getRect(last).bottom,
      tester.getRect(listPart('list')).bottom - 16,
    );
  });

  testWidgets('the rows fill whole pixels at 1.25', (tester) async {
    await pumpNotesList(tester, pixelRatio: 1.25);

    for (final key in [
      'section:0',
      'section:1',
      'folder:house',
      'note:moving',
      'note:gifts',
      'none',
      'icon',
      'name',
      'side',
    ]) {
      for (final element in listPart(key).evaluate()) {
        final box = element.renderObject! as RenderBox;
        final top = box.localToGlobal(Offset.zero).dy * 1.25;
        expect(
          top,
          moreOrLessEquals(top.roundToDouble(), epsilon: 0.02),
          reason: key,
        );
      }
    }
  });
}
