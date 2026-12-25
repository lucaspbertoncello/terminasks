import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/notes/book/note_book.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/notes/list/notes_list.dart';
import 'package:terminasks/ui/notes/list/notes_prompt.dart';
import 'package:terminasks/ui/notes/panel/notes_head.dart';
import 'package:terminasks/ui/notes/panel/notes_panel_frame.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';

import '../fakes/fake_notes_list_actions.dart';
import '../look/notes_scene.dart';
import '../look/pump_look.dart';
import '../look/today_look.dart';
import '../notes/head_chips.dart';
import '../pixels/capture_pixels.dart';
import 'pump_themed.dart';

/// What is keyed [key] in the list, or keyed [part] inside of it.
Finder listPart(String key, [String? part]) {
  final owner = find.byKey(ValueKey(key));
  return part == null
      ? owner
      : find.descendant(of: owner, matching: find.byKey(ValueKey(part)));
}

/// The list of the notes of the scene, or of [book], with what is given.
NotesList notesListOf(
  WidgetTester tester, {
  NoteBook? book,
  Set<String> folded = const {},
  NotesPrompt? prompt,
  FakeNotesListActions? actions,
  ScrollController? controller,
}) {
  final scene = notesScene();
  final scrolling = controller ?? ScrollController();
  if (controller == null) {
    addTearDown(scrolling.dispose);
  }
  return NotesList(
    book: book ?? scene.book,
    foldedFolders: folded,
    prompt: prompt,
    today: Day.of(scene.now),
    actions: actions ?? FakeNotesListActions(),
    controller: scrolling,
  );
}

/// Shows the list alone at the corner of the screen, on the ground of the
/// panel, as large as the list of a panel of 480 px in a window of 1080.
///
/// Showing it again keeps what has not changed, as in the app.
Future<void> pumpNotesList(
  WidgetTester tester, {
  NoteBook? book,
  Set<String> folded = const {},
  NotesPrompt? prompt,
  FakeNotesListActions? actions,
  ScrollController? controller,
  Tone tone = Tone.dark,
  double pixelRatio = 1,
  bool isMotionReduced = false,
}) {
  return pumpThemed(
    tester,
    Align(
      alignment: Alignment.topLeft,
      child: RepaintBoundary(
        key: capturedKey,
        child: ColoredBox(
          color: clayPalette(tone).bg1,
          child: SizedBox(
            // The panel without its border, which is one physical pixel.
            width: 480 - 1 / pixelRatio,
            height: 957,
            child: notesListOf(
              tester,
              book: book,
              folded: folded,
              prompt: prompt,
              actions: actions,
              controller: controller,
            ),
          ),
        ),
      ),
    ),
    tone: tone,
    pixelRatio: pixelRatio,
    isMotionReduced: isMotionReduced,
  );
}

/// Shows the panel with the list where today's app has it in [state], and
/// returns what was measured there.
Future<TodayLook> pumpNotesLook(
  WidgetTester tester,
  String state, {
  required Tone tone,
  NoteBook? book,
  Set<String> folded = const {},
  NotesPrompt? prompt,
}) async {
  final look = TodayLook.read(state, file: 'notes_look.json');
  // The states that did not measure the panel had it in the same place.
  final panel =
      look.parts['notes'] ??
      TodayLook.read('list', file: 'notes_look.json').parts['notes']!;
  await pumpLook(
    tester,
    look,
    NotesPanelFrame(
      head: NotesHead(title: 'notas', onClose: () {}, actions: headChips()),
      child: notesListOf(tester, book: book, folded: folded, prompt: prompt),
    ),
    at: panel.rect,
    tone: tone,
    fills: true,
  );
  await tester.pumpAndSettle();
  return look;
}

/// Whether [path] is a part of the list, and not of what is around it.
bool isOfList(String path) {
  return path == 'list' ||
      ['list/', 'section:', 'folder:', 'note:', 'empty'].any(path.startsWith);
}
