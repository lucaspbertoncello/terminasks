import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/notes/book/note_book.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/domain/tasks/task_status.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';

import '../support/look/look_differences.dart';
import '../support/look/notes_scene.dart';
import '../support/look/today_look.dart';
import '../support/pixels/capture_pixels.dart';
import '../support/pixels/compare_colors.dart';
import '../support/pixels/with_shadows.dart';
import '../support/platform/on_windows.dart';
import '../support/pump/pump_notes.dart';
import '../support/tasks/tasks_in_a_row.dart';

// Ours has a date, which cuts it before: `notes_list_test.dart` looks at it.
const String _cutByTheDate = 'note:recipes/name';

// It was measured beside `escuro`. The color of the mark in the light was taken
// where it is there, and is looked at apart.
const String _markPath = 'notesButton/mark';
const double _letterOfTheTone = 7.8;

// Read in `list-dark.png` and `list-light.png` at (1650, 38), over the panel.
const Map<Tone, Color> _shadeToday = {
  Tone.dark: Color(0xFF232321),
  Tone.light: Color(0xFFEDEBE2),
};

Future<List<String>> _differences(
  WidgetTester tester,
  TodayLook look, {
  required Tone tone,
  required bool Function(String path) covers,
}) {
  final isLight = tone == Tone.light;
  return lookDifferences(
    tester,
    look,
    tone: tone,
    covers: (path) =>
        covers(path) &&
        path != _cutByTheDate &&
        !(isLight && path == _markPath),
    shiftOf: (path) => Offset(
      isLight && path.startsWith('notesButton') ? _letterOfTheTone : 0,
      0,
    ),
  );
}

void main() {
  final scene = notesScene();
  for (final tone in Tone.values) {
    for (final (state, book) in [
      ('list', scene.book),
      ('listEmpty', NoteBook.empty),
      ('listScrolled', scene.many),
    ]) {
      testWidgets('the app is the one of today in $state, in ${tone.code}', (
        tester,
      ) async {
        final look = TodayLook.read(state, file: 'notes_look.json');
        await pumpNotes(
          tester,
          book: book,
          // A column with no task has a part with a name of the list.
          tasks: [
            for (final status in TaskStatus.values)
              ...tasksInARow(status, 1, name: status.code),
          ],
          tone: tone,
          physicalSize: look.window,
        );

        final differences = await _differences(
          tester,
          look,
          tone: tone,
          covers: (_) => true,
        );

        expect(differences, isEmpty);
      }, variant: onWindows);
    }

    testWidgets('with the panel closed, the status bar is the one of today, in '
        '${tone.code}', (tester) async {
      await pumpNotes(tester, isOpen: false, tone: tone);

      final differences = await _differences(
        tester,
        TodayLook.read('board', file: 'board_look_notes.json'),
        tone: tone,
        covers: (path) =>
            path == 'mode' || path == 'clock' || path.startsWith('notesButton'),
      );

      expect(differences, isEmpty);
      // Where today's app has the middle of the mark.
      final photo = await capturePixels(tester);
      expect(
        photo.at(tone == Tone.dark ? 1795 : 1803, 1063),
        clayPalette(tone).accent,
      );
    }, variant: onWindows);

    testWidgets('the shadow of the panel falls on the bar at the top, and not '
        'on the status bar, in ${tone.code}', (tester) async {
      await withShadows(() async {
        await pumpNotes(tester, tone: tone);

        final photo = await capturePixels(tester);
        final shade = photo.at(1650, 38);
        expect(
          isCloseColor(shade, _shadeToday[tone] ?? shade, 2),
          isTrue,
          reason: colorCode(shade),
        );
        expect(photo.at(1650, 1047), clayPalette(tone).bg1);
      });
    }, variant: onWindows);
  }
}
