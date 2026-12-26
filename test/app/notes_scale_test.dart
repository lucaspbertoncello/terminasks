import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/notes/links/note_length.dart';
import 'package:terminasks/domain/tasks/task_status.dart';
import 'package:terminasks/ui/board/card/task_card.dart';
import 'package:terminasks/ui/board/columns/board_columns.dart';
import 'package:terminasks/ui/notes/list/notes_list.dart';
import 'package:terminasks/ui/notes/text/note_box_area.dart';
import 'package:terminasks/ui/notes/text/note_field.dart';
import 'package:terminasks/ui/notes/text/note_link_area.dart';

import '../support/input/click_on.dart';
import '../support/input/write_in_note.dart';
import '../support/look/shown_lines.dart';
import '../support/motion/watch_builds.dart';
import '../support/notes/crowded_notes.dart';
import '../support/notes/notes_list_scene.dart';
import '../support/platform/on_windows.dart';
import '../support/pump/pump_day.dart';
import '../support/pump/pump_layers.dart';
import '../support/pump/pump_note_page.dart';
import '../support/pump/pump_notes.dart';
import '../support/pump/pump_writing.dart';
import '../support/tasks/tasks_in_a_row.dart';

/// Shows the app with the crowded notes, and opens the list as a person does.
Future<void> _openList(WidgetTester tester) async {
  await pumpDay(
    tester,
    tasks: tasksInARow(TaskStatus.todo, 12),
    book: crowdedBook(),
    bodies: {'note0': crowdedText()},
  );
  await clickOn(tester, notesButton);
  await settleLayer(tester);
}

/// The same, with the longest note open.
Future<void> _openNote(WidgetTester tester) async {
  await _openList(tester);
  await clickOn(tester, find.text('nota 000'));
  await settleLayer(tester);
}

/// What the database has in [column] of the longest note.
Future<Object?> _saved(WidgetTester tester, String column) async {
  final rows = await savedRows(tester, 'notes');
  return rows.singleWhere((row) => row['id'] == 'note0')[column];
}

void main() {
  testWidgets('the list opens with 500 notes in 40 folders', (tester) async {
    await _openList(tester);

    // One look at the whole tree: a finder for each row would take seconds.
    final rows = {
      for (final widget in tester.widgetList(
        find.descendant(
          of: find.byType(NotesList),
          matching: find.byWidgetPredicate((it) => it.key is ValueKey<String>),
        ),
      ))
        (widget.key! as ValueKey<String>).value,
    };
    expect(rows.where((key) => key.startsWith('folder:')), hasLength(40));
    expect(rows.where((key) => key.startsWith('note:')), hasLength(500));
  }, variant: onWindows);

  testWidgets('a note of 20 thousand letters opens with its 200 links and its '
      '300 boxes, and scrolls to its last line', (tester) async {
    expect(crowdedText(), hasLength(maxNoteLength - crowdedRoomLeft));

    await _openNote(tester);
    expect(find.byType(NoteLinkArea), findsNWidgets(crowdedLinks));
    expect(find.byType(NoteBoxArea), findsNWidgets(crowdedBoxes));
    final room = tester.getRect(noteTextPlace);
    Rect lastLine() => shownLines(shownTexts(tester).last).last.place;
    expect(shownTexts(tester).last.text.toPlainText(), crowdedEnd);
    expect(lastLine().top, greaterThan(room.bottom));

    await tester.sendKeyEvent(LogicalKeyboardKey.end);
    await tester.pumpAndSettle();

    expect(lastLine().top, greaterThan(room.top));
    expect(lastLine().bottom, lessThan(room.bottom));
  }, variant: onWindows);

  testWidgets('a letter in the longest text is saved, and the board is not '
      'built again for it', (tester) async {
    await _openNote(tester);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    final built = watchBuilds();

    await insertInNote(tester, 'x');
    await letSave(tester);

    expect(await _saved(tester, 'body'), '${crowdedText()}x');
    _expectNoBoard(built);
  }, variant: onWindows);

  testWidgets('a letter in the title is saved, and neither the board nor the '
      'text is built again for it', (tester) async {
    await _openNote(tester);
    await clickOn(tester, noteTitle);
    await settleLayer(tester);
    final built = watchBuilds();

    await writeText(tester, 'nota 000x');
    await letSave(tester);

    expect(await _saved(tester, 'title'), 'nota 000x');
    _expectNoBoard(built);
    expect(built, isNot(contains(NoteField)));
  }, variant: onWindows);
}

void _expectNoBoard(Set<Type> built) {
  expect(built, contains(EditableText));
  expect(built, isNot(contains(BoardColumns)));
  expect(built, isNot(contains(TaskCard)));
}
