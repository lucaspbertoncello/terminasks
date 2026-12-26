import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/notes/book/note.dart';
import 'package:terminasks/domain/notes/book/note_book.dart';
import 'package:terminasks/domain/notes/book/note_folder.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/notes/page/note_page.dart';
import 'package:terminasks/ui/notes/panel/notes_head.dart';
import 'package:terminasks/ui/notes/panel/notes_panel_frame.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';

import '../fakes/fake_note_page_actions.dart';
import '../look/notes_scene.dart';
import '../look/pump_look.dart';
import '../look/today_look.dart';
import 'pump_themed.dart';

/// The field of the title of the open note.
final Finder noteTitle = find.descendant(
  of: find.byKey(const ValueKey('title')),
  matching: find.byType(EditableText),
);

/// The button of the folder of the open note.
final Finder noteFolder = find.byKey(const ValueKey('folder'));

/// `excluir` of the open note.
final Finder noteDelete = find.byKey(const ValueKey('delete'));

/// The list of the folders where the note can go.
final Finder noteFolderList = find.byKey(const ValueKey('folders'));

/// Where the text of the open note goes.
final Finder noteTextPlace = find.byKey(const ValueKey('text'));

/// What is in the field of the title.
TextEditingController titleText(WidgetTester tester) {
  return tester.widget<EditableText>(noteTitle).controller;
}

DateTime get _aDay => notesScene().now;

/// The page of the note `moving` of the scene, or of [id] in [book], with what
/// is given.
NotePage notePageOf({
  NoteBook? book,
  String id = 'moving',
  bool isAsking = false,
  FakeNotePageActions? actions,
  Widget text = const SizedBox.expand(),
}) {
  final shown = book ?? notesScene().book;
  return NotePage(
    note: shown.find(id)!,
    folders: shown.folders,
    isAsking: isAsking,
    actions: actions ?? FakeNotePageActions(),
    text: text,
  );
}

/// A book with the note `moving`, called [title], in the folder `house`, called
/// [folder].
NoteBook bookNamed({String title = 'mudança', String folder = 'casa'}) {
  return bookOf(
    [NoteFolder(id: 'house', name: folder, createdAt: _aDay)],
    folderId: 'house',
    title: title,
  );
}

/// A book of [folders] with the note `moving`, called [title], in [folderId].
NoteBook bookOf(
  List<NoteFolder> folders, {
  required String folderId,
  String title = 'mudança',
}) {
  return NoteBook(
    folders: folders,
    notes: [
      Note(
        id: 'moving',
        title: title,
        folderId: folderId,
        createdAt: _aDay,
        changedAt: _aDay,
      ),
    ],
  );
}

/// Shows [page] alone, at the corner of the screen, in the room it has in a
/// panel of 480 px.
Future<void> pumpNotePage(
  WidgetTester tester,
  NotePage page, {
  Tone tone = Tone.dark,
  double pixelRatio = 1,
}) {
  return pumpThemed(
    tester,
    Align(
      alignment: Alignment.topLeft,
      child: SizedBox(
        // The panel without its border, which is one physical pixel.
        width: 480 - 1 / pixelRatio,
        height: 600,
        // A click is only heard over something painted.
        child: ColoredBox(color: clayPalette(tone).bg1, child: page),
      ),
    ),
    tone: tone,
    pixelRatio: pixelRatio,
  );
}

/// Shows the panel with [page] where today's app has it in [state], and returns
/// what was measured there.
Future<TodayLook> pumpNotePageLook(
  WidgetTester tester,
  String state, {
  required Tone tone,
  NotePage? page,
}) async {
  final look = TodayLook.read(state, file: 'notes_look.json');
  // The states that did not measure the panel had it in the same place.
  final panel =
      look.parts['notes'] ??
      TodayLook.read('note', file: 'notes_look.json').parts['notes']!;
  await pumpLook(
    tester,
    look,
    NotesPanelFrame(
      head: NotesHead(title: 'nota', onBack: () {}, onClose: () {}),
      child: page ?? notePageOf(),
    ),
    at: panel.rect,
    tone: tone,
    fills: true,
  );
  await tester.pumpAndSettle();
  return look;
}
