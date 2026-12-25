import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/notes/panel/note_save_status.dart';
import 'package:terminasks/ui/notes/panel/notes_head.dart';
import 'package:terminasks/ui/notes/panel/notes_panel_frame.dart';

import '../../../support/input/add_mouse.dart';
import '../../../support/look/look_differences.dart';
import '../../../support/look/pump_look.dart';
import '../../../support/look/today_look.dart';
import '../../../support/notes/head_chips.dart';

/// The head of the list of notes, or of the open note.
NotesHead _head({
  bool isNote = false,
  NoteSaveStatus status = NoteSaveStatus.none,
}) {
  return NotesHead(
    title: isNote ? 'nota' : 'notas',
    status: status,
    onBack: isNote ? () {} : null,
    onClose: () {},
    actions: isNote ? const [] : headChips(),
  );
}

Future<TodayLook> _pumpPanel(
  WidgetTester tester,
  String state,
  NotesHead head, {
  required Tone tone,
}) async {
  final look = TodayLook.read(state, file: 'notes_look.json');
  await pumpLook(
    tester,
    look,
    NotesPanelFrame(head: head, child: const SizedBox()),
    at: TodayLook.read('list', file: 'notes_look.json').parts['notes']!.rect,
    tone: tone,
    fills: true,
  );
  return look;
}

void main() {
  for (final tone in Tone.values) {
    for (final (state, head, covers) in [
      ('list', _head(), {'notes', 'heading', 'newNote', 'newFolder', 'close'}),
      ('listEmpty', _head(), {'notes', 'heading', 'newNote', 'newFolder'}),
      ('note', _head(isNote: true), {'notes', 'heading', 'back', 'close'}),
      (
        'stateEditing',
        _head(isNote: true, status: NoteSaveStatus.editing),
        {'heading', 'back', 'state', 'close'},
      ),
    ]) {
      testWidgets('is as today in $state, in ${tone.code}', (tester) async {
        final look = await _pumpPanel(tester, state, head, tone: tone);

        final differences = await lookDifferences(
          tester,
          look,
          tone: tone,
          covers: covers.contains,
        );

        expect(differences, isEmpty);
      });
    }

    for (final (state, part, isNote) in [
      ('hover', 'newNote', false),
      ('hover', 'close', false),
      ('noteHover', 'back', true),
    ]) {
      testWidgets('$part under the mouse is as today, in ${tone.code}', (
        tester,
      ) async {
        final head = _head(isNote: isNote);
        final look = await _pumpPanel(tester, state, head, tone: tone);
        final mouse = await addMouse(tester);
        await mouse.moveTo(look.parts[part]!.rect.center);
        await tester.pumpAndSettle();

        final differences = await lookDifferences(
          tester,
          look,
          tone: tone,
          covers: (path) => path == part,
        );

        expect(differences, isEmpty);
      });
    }
  }
}
