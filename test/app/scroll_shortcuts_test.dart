import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/tasks/task_status.dart';
import 'package:terminasks/ui/notes/focus/notes_place.dart';
import 'package:terminasks/ui/notes/list/notes_list.dart';

import '../support/input/focus_task.dart';
import '../support/input/press_with_control.dart';
import '../support/look/notes_scene.dart';
import '../support/notes/notes_places.dart';
import '../support/platform/on_windows.dart';
import '../support/pump/pump_agenda_day.dart';
import '../support/pump/pump_columns.dart';
import '../support/pump/pump_day.dart';
import '../support/pump/pump_note_text.dart';
import '../support/pump/pump_notes.dart';
import '../support/pump/pump_scroll_keys.dart';
import '../support/scroll/scroll_in.dart';
import '../support/tasks/agenda_tasks.dart';
import '../support/tasks/tasks_in_a_row.dart';

const Size _smallest = Size(980, 640);

/// Shows the app with the focus in what scrolls, and gives who scrolls it.
typedef _Place = Future<ScrollPosition> Function(WidgetTester tester);

Future<ScrollPosition> _onColumn(WidgetTester tester) async {
  final tasks = tasksInARow(TaskStatus.todo, 12);
  await pumpDay(tester, tasks: tasks, physicalSize: _smallest);
  await focusTask(tester, 'task0');
  return scrollIn(tester, columnOf(TaskStatus.todo));
}

Future<ScrollPosition> _onAgenda(WidgetTester tester) async {
  await pumpAgendaDay(
    tester,
    tasks: [timedTask('noon', start: 12, end: 13)],
    physicalSize: _smallest,
  );
  await focusTask(tester, 'noon');
  return agendaScroll(tester);
}

Future<ScrollPosition> _onNotes(WidgetTester tester) async {
  final many = notesScene().many;
  await pumpNotes(tester, book: many, physicalSize: _smallest);
  await tabTo(tester, (spot: NotesSpot.folder, id: many.folders.first.id));
  return tester.widget<NotesList>(find.byType(NotesList)).controller.position;
}

Future<ScrollPosition> _onNoteText(WidgetTester tester) {
  return pumpNoteText(tester, longNote);
}

void main() {
  for (final (name, show) in <(String, _Place)>[
    ('a column of the board', _onColumn),
    ('the agenda', _onAgenda),
    ('the list of notes', _onNotes),
    ('the text of a note', _onNoteText),
  ]) {
    testWidgets('in $name Ctrl and an arrow scroll nothing, and Page Down and '
        'Page Up do', (tester) async {
      final scroll = await show(tester);
      await tester.pump(const Duration(seconds: 1));
      final focused = FocusManager.instance.primaryFocus;
      final start = (scroll.maxScrollExtent / 2).roundToDouble();
      scroll.jumpTo(start);
      await tester.pump();

      for (final key in const [
        LogicalKeyboardKey.arrowDown,
        LogicalKeyboardKey.arrowUp,
        LogicalKeyboardKey.arrowRight,
        LogicalKeyboardKey.arrowLeft,
      ]) {
        await pressWithControl(tester, key);
        await tester.pumpAndSettle();
        expect(scroll.pixels, start, reason: 'Ctrl+${key.keyLabel}');
      }
      expect(FocusManager.instance.primaryFocus, focused);

      await pressAndRest(tester, LogicalKeyboardKey.pageDown);
      expect(scroll.pixels, greaterThan(start));
      final below = scroll.pixels;
      await pressAndRest(tester, LogicalKeyboardKey.pageUp);
      expect(scroll.pixels, lessThan(below));
    }, variant: onWindows);
  }
}
