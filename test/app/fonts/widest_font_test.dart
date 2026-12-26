import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/settings/app_font.dart';
import 'package:terminasks/domain/tasks/task_status.dart';
import 'package:terminasks/ui/board/day/open_day_provider.dart';
import 'package:terminasks/ui/board/layer/board_layer.dart';

import '../../support/fonts/load_app_fonts.dart';
import '../../support/input/click_on.dart';
import '../../support/platform/on_windows.dart';
import '../../support/pump/pump_agenda_day.dart';
import '../../support/pump/pump_board.dart';
import '../../support/pump/pump_day.dart';
import '../../support/pump/pump_layers.dart';
import '../../support/pump/pump_note_page.dart';
import '../../support/pump/pump_notes.dart';
import '../../support/pump/pump_routines.dart';
import '../../support/pump/pump_task_form.dart';
import '../../support/pump/pump_week.dart';
import '../../support/tasks/tasks_in_a_row.dart';

const AppFont _widest = AppFont.martian;
const Size _smallest = Size(980, 640);

/// Expects each of [parts] to be whole inside of [box], and none over another.
/// What does not fit in its place also fails the test, by itself.
void _expectWholeIn(WidgetTester tester, Rect box, List<String> parts) {
  final places = [for (final part in parts) tester.getRect(formPart(part))];
  for (final (index, place) in places.indexed) {
    expect(box.expandToInclude(place), box, reason: parts[index]);
    for (final other in places.skip(index + 1)) {
      expect(place.overlaps(other), isFalse, reason: parts[index]);
    }
  }
}

void main() {
  setUpAll(loadAppFonts);

  testWidgets('the help fits', (tester) async {
    await pumpDay(tester, font: _widest, physicalSize: _smallest);

    layersOf(tester).open(const HelpLayer());
    await settleLayer(tester);

    _expectWholeIn(tester, Offset.zero & _smallest, ['help']);
  });

  testWidgets('the form of a new task fits', (tester) async {
    await pumpDay(tester, font: _widest, physicalSize: _smallest);

    await openNewTask(tester);

    _expectWholeIn(tester, tester.getRect(formBox), ['cancel', 'submit']);
  });

  testWidgets('the form of a fixed task fits, also with the question', (
    tester,
  ) async {
    await pumpRoutines(tester, 'form', font: _widest, physicalSize: _smallest);

    for (final parts in const [
      ['delete', 'cancel', 'onlyThisDay', 'submit'],
      ['deleteDay', 'deleteStop', 'deleteKeep'],
    ]) {
      _expectWholeIn(tester, tester.getRect(formBox), parts);
      expect({
        for (final part in parts) tester.getRect(formPart(part)).center.dy,
      }, hasLength(1));
      await clickOn(tester, formPart(parts.first));
      await settleLayer(tester);
    }
  });

  testWidgets('the buttons of a fixed task of a day that is past take two '
      'lines', (tester) async {
    await pumpRoutines(
      tester,
      'formPast',
      font: _widest,
      physicalSize: _smallest,
    );

    Rect placeOf(String part) => tester.getRect(formPart(part));
    const saving = ['cancel', 'onlyThisDay', 'submit'];
    final box = placeOf('form');
    _expectWholeIn(tester, box, ['delete', ...saving]);
    for (final part in saving) {
      expect(placeOf(part).top, placeOf('delete').bottom + 8, reason: part);
    }
    final side = placeOf('delete').left - box.left;
    expect(box.right - placeOf('submit').right, side);
  });

  testWidgets('the calendar fits', (tester) async {
    await pumpBoard(tester, 'boardSmallest', font: _widest);

    layersOf(tester).open(const MonthCalendarLayer());
    await settleLayer(tester);

    _expectWholeIn(tester, Offset.zero & _smallest, ['calendar']);
    final calendar = formPart('calendar');
    expect(
      find.descendant(of: calendar, matching: find.text('31')),
      findsOneWidget,
    );
  });

  testWidgets('the agenda fits, with all of its days', (tester) async {
    await pumpAgendaDay(
      tester,
      tasks: tasksInARow(TaskStatus.todo, 3),
      font: _widest,
      physicalSize: _smallest,
    );

    final monday = measuredDay.weekStart;
    _expectWholeIn(tester, tester.getRect(agendaPane), [
      for (var index = 0; index < DateTime.daysPerWeek; index++)
        'header:${monday.addDays(index).code}',
    ]);
  });

  testWidgets('the panel of the notes fits, with its list', (tester) async {
    await pumpNotes(tester, font: _widest, physicalSize: _smallest);

    _expectWholeIn(tester, Offset.zero & _smallest, ['notes']);
    _expectWholeIn(tester, tester.getRect(notesPanel), [
      'newNote',
      'newFolder',
      'list',
    ]);
  });

  testWidgets('an open note fits, with its buttons', (tester) async {
    await pumpNotes(tester, font: _widest, physicalSize: _smallest);

    await clickOn(tester, find.text('mudança'));
    await settleLayer(tester);

    _expectWholeIn(tester, tester.getRect(notesPanel), [
      'back',
      'heading',
      'close',
      'folder',
      'delete',
      'text',
      'foot',
    ]);
    // The least that is left for the title beside the buttons.
    final title = tester.getRect(noteTitle);
    expect(title.width, greaterThanOrEqualTo(120));
    expect(title.right, lessThan(tester.getRect(noteFolder).left));
  });

  for (final day in [Day(2026, 12, 21), Day(2026, 12, 27)]) {
    testWidgets('the days scroll before they reach hoje, with ${day.code} '
        'whole in sight', (tester) async {
      final container = await pumpBoard(tester, 'boardSmallest', font: _widest);

      container.read(openDayProvider.notifier).open(day);
      await settleLayer(tester);

      final [previous, open, next, today, newTask] = [
        for (final part in [
          'weekPrevious',
          'day:${day.code}',
          'weekNext',
          'todayButton',
          'newTaskButton',
        ])
          tester.getRect(weekPart(part)),
      ];
      expect(previous.right, lessThan(open.left));
      expect(open.right, lessThan(next.left));
      expect(next.right, lessThan(today.left));
      expect(today.right, lessThan(newTask.left));
      expect(tester.getRect(weekPart('dayIndicator')), open);
    }, variant: onWindows);
  }
}
