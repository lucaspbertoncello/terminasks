import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/views/app_view.dart';
import 'package:terminasks/ui/board/day/open_day_provider.dart';
import 'package:terminasks/ui/board/selection/selected_task_provider.dart';
import 'package:terminasks/ui/notes/focus/notes_place.dart';
import 'package:terminasks/ui/views/initial_view_provider.dart';
import 'package:terminasks/ui/views/view_provider.dart';

import '../support/input/click_on.dart';
import '../support/input/has_focus.dart';
import '../support/input/press_character.dart';
import '../support/notes/notes_places.dart';
import '../support/platform/on_windows.dart';
import '../support/pump/pump_agenda_day.dart';
import '../support/pump/pump_layers.dart';
import '../support/pump/pump_notes.dart';
import '../support/tasks/agenda_tasks.dart';

/// Shows the agenda with two blocks of today, `noon` and `evening`, the first
/// one selected.
Future<ProviderContainer> _pump(WidgetTester tester) async {
  final container = await pumpNotes(
    tester,
    tasks: [
      timedTask('noon', start: 12, end: 14),
      timedTask('evening', start: 17, end: 19),
    ],
    isOpen: false,
    overrides: [initialViewProvider.overrideWithValue(AppView.agenda)],
  );
  await _press(tester, 'j');
  expect(container.read(selectedTaskProvider), 'noon');
  return container;
}

Future<void> _press(WidgetTester tester, String character) async {
  await pressCharacter(tester, character);
  await settleLayer(tester);
}

/// Clicks where the panel has nothing, which lets its focus go.
Future<void> _leavePanel(WidgetTester tester) async {
  await tester.tapAt(blankOfPanel, kind: PointerDeviceKind.mouse);
  await tester.pump();
  expect(placeInFocus(tester), isNull);
}

void main() {
  testWidgets('b opens the notes over the agenda, which stays as wide as it '
      'was, and b closes them', (tester) async {
    final container = await _pump(tester);
    final pane = tester.getRect(agendaPane);
    final scroll = agendaScroll(tester).pixels;

    await _press(tester, 'b');
    expect(notesPanel, findsOneWidget);
    expect(placeInFocus(tester), addNotePlace);
    expect(tester.getRect(agendaPane), pane);
    expect(tester.getRect(notesPanel).left, lessThan(pane.right));

    await _leavePanel(tester);
    await _press(tester, 'b');

    expect(notesPanel, findsNothing);
    expect(tester.getRect(agendaPane), pane);
    expect(agendaScroll(tester).pixels, scroll);
    expect(container.read(selectedTaskProvider), 'noon');
  }, variant: onWindows);

  testWidgets('Esc closes the notes and gives the focus back to the block', (
    tester,
  ) async {
    await _pump(tester);
    await _press(tester, 'b');

    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await settleLayer(tester);

    expect(notesPanel, findsNothing);
    expect(hasFocus(tester, agendaBlock('noon')), isTrue);
  }, variant: onWindows);

  testWidgets('the arrows and Enter of the notes do not touch the agenda', (
    tester,
  ) async {
    final container = await _pump(tester);
    final day = container.read(openDayProvider);
    final scroll = agendaScroll(tester).pixels;
    await _press(tester, 'b');
    await tabTo(tester, (spot: NotesSpot.note, id: 'gifts'));

    for (final key in [
      LogicalKeyboardKey.arrowDown,
      LogicalKeyboardKey.arrowRight,
      LogicalKeyboardKey.arrowUp,
      LogicalKeyboardKey.arrowLeft,
      LogicalKeyboardKey.enter,
    ]) {
      await tester.sendKeyEvent(key);
      await settleLayer(tester);
      expect(container.read(selectedTaskProvider), 'noon');
      expect(container.read(openDayProvider), day);
      expect(agendaScroll(tester).pixels, scroll);
      expect(formBox, findsNothing);
    }

    expect(placeInFocus(tester), textPlace);
  }, variant: onWindows);

  testWidgets('with the focus in the notes, v is a letter and the agenda '
      'stays', (tester) async {
    final container = await _pump(tester);
    await _press(tester, 'b');

    expect(await pressCharacter(tester, 'v'), isFalse);
    await settleLayer(tester);

    expect(container.read(viewProvider), AppView.agenda);
    expect(placeInFocus(tester), addNotePlace);
  }, variant: onWindows);

  testWidgets('with the focus out of the notes, v changes the view under them '
      'and they stay open', (tester) async {
    final container = await _pump(tester);
    await _press(tester, 'b');
    await _leavePanel(tester);

    for (final view in [AppView.heatmap, AppView.board, AppView.agenda]) {
      await _press(tester, 'v');
      expect(container.read(viewProvider), view);
      expect(notesPanel, findsOneWidget);
    }
  }, variant: onWindows);

  testWidgets('a click on a block with the notes open chooses its task and '
      'opens it, over them', (tester) async {
    final container = await _pump(tester);
    await _press(tester, 'b');

    await clickOn(tester, agendaBlock('evening', 'title'));
    await settleLayer(tester);

    expect(container.read(selectedTaskProvider), 'evening');
    expect(formBox, findsOneWidget);
    expect(notesPanel, findsOneWidget);
  }, variant: onWindows);
}
