import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/notes/links/link_actions_provider.dart';
import 'package:terminasks/ui/notes/links/link_place.dart';
import 'package:terminasks/ui/notes/text/note_field.dart';
import 'package:terminasks/ui/notes/text/note_text_controller.dart';
import 'package:terminasks/ui/shared/scroll/terminal_scroll_area.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';

import '../pixels/capture_pixels.dart';
import 'pump_note_reading.dart';
import 'pump_themed.dart';

/// A note that is being written on the screen, for a test to act on. The bodies
/// are the ones that were told, in order.
final class WrittenNote {
  /// Creates the note [text] of the field that has [focus].
  WrittenNote(this.text, this.focus, this.scroll);

  /// What is in the field.
  final NoteTextController text;

  /// The focus of the field.
  final FocusNode focus;

  /// Who scrolls it.
  final ScrollController scroll;

  /// What was told of each change.
  final List<String> told = [];

  /// The numbers of the links that were opened.
  final List<int> opened = [];

  /// Where the menu of a link was asked for.
  final List<LinkPlace> menus = [];

  /// How many times the person left.
  int leaves = 0;

  /// How many boxes were turned.
  int boxes = 0;
}

/// The field of [note], in an area that scrolls as the one of the page.
Widget writingOf(WrittenNote note, {bool isWriting = true}) {
  return TerminalScrollArea(
    controller: note.scroll,
    keepsBarRoom: true,
    child: ConstrainedBox(
      constraints: BoxConstraints(minHeight: readingRoom.height),
      child: Consumer(
        builder: (_, ref, _) => NoteField(
          controller: note.text,
          focusNode: note.focus,
          isWriting: isWriting,
          onChanged: () => note.told.add(note.text.body),
          onLeave: () => note.leaves++,
          onLinkMenu: note.menus.add,
          onOpenLink: note.opened.add,
          onLinkChanged: () => ref.read(linkActionsProvider).tellChanged(),
          onBoxTurned: () => note.boxes++,
        ),
      ),
    ),
  );
}

/// The note [body], ready to be written with [writingOf].
WrittenNote writtenNote(String body) {
  final note = WrittenNote(
    NoteTextController(body),
    FocusNode(),
    ScrollController(),
  );
  addTearDown(note.text.dispose);
  addTearDown(note.focus.dispose);
  addTearDown(note.scroll.dispose);
  return note;
}

/// Shows the note [body] being written, alone in the room of a reading, with
/// the focus and the caret at its start.
Future<WrittenNote> pumpNoteField(
  WidgetTester tester,
  String body, {
  Tone tone = Tone.dark,
}) async {
  final note = writtenNote(body);
  await pumpThemed(
    tester,
    ProviderScope(
      child: RepaintBoundary(
        key: capturedKey,
        child: Align(
          alignment: Alignment.topLeft,
          child: ColoredBox(
            color: clayPalette(tone).bg1,
            child: SizedBox.fromSize(size: readingRoom, child: writingOf(note)),
          ),
        ),
      ),
    ),
    tone: tone,
    physicalSize: const Size(600, 700),
  );
  note.focus.requestFocus();
  await tester.pump();
  return note;
}
