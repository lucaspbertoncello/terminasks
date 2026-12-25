import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/status_bar/notes_button.dart';

import '../../support/input/add_mouse.dart';
import '../../support/look/look_differences.dart';
import '../../support/look/pump_and_compare.dart';
import '../../support/look/today_look.dart';

/// The parts whose points were measured where they are in [tone]. In the light,
/// the name of the tone beside the button is one letter shorter, and the point
/// of the mark was taken 8 px to the right of where the button is in the file:
/// `notes_button_test.dart` looks at its color.
Set<String> _measured(Tone tone, {required bool hasNotes}) => {
  'notesButton',
  'notesButton/name',
  if (hasNotes && tone == Tone.dark) 'notesButton/mark',
};

void main() {
  for (final tone in Tone.values) {
    for (final (file, state, isOpen, hasNotes) in [
      ('notes_look.json', 'list', true, true),
      ('notes_look.json', 'listEmpty', true, false),
      ('board_look_notes.json', 'board', false, true),
    ]) {
      testWidgets('is as today in $state, in ${tone.code}', (tester) async {
        final differences = await pumpAndCompare(
          tester,
          TodayLook.read(state, file: file),
          NotesButton(isOpen: isOpen, hasNotes: hasNotes, onPressed: () {}),
          at: 'notesButton',
          covers: _measured(tone, hasNotes: hasNotes),
          tone: tone,
        );

        expect(differences, isEmpty);
      });
    }

    testWidgets('under the mouse it is as today, in ${tone.code}', (
      tester,
    ) async {
      final look = TodayLook.read('hover', file: 'notes_look.json');
      await pumpAndCompare(
        tester,
        look,
        NotesButton(isOpen: false, hasNotes: true, onPressed: () {}),
        at: 'notesButton',
        covers: _measured(tone, hasNotes: true),
        tone: tone,
      );
      final mouse = await addMouse(tester);
      await mouse.moveTo(look.parts['notesButton']!.rect.center);
      await tester.pumpAndSettle();

      final differences = await lookDifferences(
        tester,
        look,
        tone: tone,
        covers: _measured(tone, hasNotes: true).contains,
      );

      expect(differences, isEmpty);
    });
  }
}
