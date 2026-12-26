import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/notes/state/note_text_provider.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';

import '../support/input/write_in_note.dart';
import '../support/look/look_differences.dart';
import '../support/look/notes_scene.dart';
import '../support/look/text_look.dart';
import '../support/look/today_look.dart';
import '../support/platform/on_windows.dart';
import '../support/pump/pump_note_text.dart';
import '../support/pump/pump_open_note.dart';
import '../support/pump/pump_writing.dart';

void main() {
  final scene = notesScene();

  for (final tone in Tone.values) {
    for (final (state, id, body) in [
      ('noteEditing', 'moving', scene.bodies['moving']),
      ('noteLongEditing', 'paint', scene.long),
      ('noteEmpty', 'packing', ''),
    ]) {
      testWidgets('the app is the one of today in $state, in ${tone.code}', (
        tester,
      ) async {
        final look = TodayLook.read(state, file: 'notes_look.json');
        await pumpOpenNote(
          tester,
          id: id,
          tone: tone,
          physicalSize: look.window,
          overrides: [noteTextProvider.overrideWith((_, _) => body)],
        );
        await clickInText(tester, letterPlace(0, 3));
        await tester.pumpAndSettle();
        expect(isInField(tester), isTrue);

        final differences = await lookDifferences(
          tester,
          look,
          tone: tone,
          // A card and a column have a title too, and what the app has around
          // the panel is not of this state.
          covers: (path) => const {
            'notes',
            'heading',
            'back',
            'state',
            'close',
            'folder',
            'delete',
            'foot',
            'text',
            'hint',
          }.contains(path.split('/').first),
        );

        expect(differences, isEmpty);
        if (look.lines.isNotEmpty) {
          expect(textDifferences(tester, look, tone: tone), isEmpty);
        }
        final caret = noteFieldText(tester).selection;
        expect(caret.isCollapsed, isTrue);
        expect(
          tester.widget<EditableText>(noteField).cursorColor,
          clayPalette(tone).accent,
        );
      }, variant: onWindows);
    }
  }

  testWidgets('a line of a long note is written where it was read', (
    tester,
  ) async {
    final scroll = await pumpNoteText(tester, longNote);
    scroll.jumpTo(240);
    await tester.pump();

    await clickInText(tester, letterPlace(5, 0));
    await tester.pumpAndSettle();

    expect(isInField(tester), isTrue);
    expect(scroll.pixels, 240);
  }, variant: onWindows);

  testWidgets('Enter in a long note brings its end into sight, and Esc leaves '
      'it there', (tester) async {
    final scroll = await pumpNoteText(tester, longNote);
    expect(scroll.pixels, 0);

    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    final place = scroll.pixels;
    expect(place, greaterThan(100));

    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(noteField, findsNothing);
    expect(scroll.pixels, place);
  }, variant: onWindows);
}
