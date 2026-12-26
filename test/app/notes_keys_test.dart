import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/domain/tasks/task_status.dart';
import 'package:terminasks/ui/board/day/open_day_provider.dart';
import 'package:terminasks/ui/board/filters/search_focus_provider.dart';
import 'package:terminasks/ui/board/layer/open_layer_provider.dart';
import 'package:terminasks/ui/board/selection/selected_task_provider.dart';
import 'package:terminasks/ui/notes/focus/notes_place.dart';
import 'package:terminasks/ui/tone/tone_provider.dart';

import '../support/input/press_character.dart';
import '../support/input/press_with_shift.dart';
import '../support/notes/notes_places.dart';
import '../support/platform/on_windows.dart';
import '../support/pump/pump_cards.dart';
import '../support/pump/pump_columns.dart';
import '../support/pump/pump_day.dart';
import '../support/pump/pump_folder_naming.dart';
import '../support/pump/pump_notes.dart';
import '../support/tasks/tasks_in_a_row.dart';

/// Shows the panel, with the focus in it, over two tasks, and `task0` selected.
Future<ProviderContainer> _pump(WidgetTester tester) async {
  final container = await pumpNotes(
    tester,
    tasks: tasksInARow(TaskStatus.todo, 2),
  );
  container.read(selectedTaskProvider.notifier).select('task0');
  await tester.pump();
  expect(placeInFocus(tester), addNotePlace);
  return container;
}

void main() {
  for (final character in ['b', 'j', 'x', 'n', '/', 'c', '?', '[', '1', ':']) {
    testWidgets('with the focus inside, $character does nothing on the board', (
      tester,
    ) async {
      final container = await _pump(tester);
      final day = container.read(openDayProvider);

      expect(await pressCharacter(tester, character), isFalse);
      await waitForDatabase(tester);

      expect(notesPanel, findsOneWidget);
      expect(placeInFocus(tester), addNotePlace);
      expect(container.read(selectedTaskProvider), 'task0');
      expect(
        find.descendant(
          of: columnOf(TaskStatus.todo),
          matching: cardPart('task0'),
        ),
        findsOneWidget,
      );
      expect(container.read(openLayerProvider), isNull);
      expect(container.read(searchFocusProvider).hasFocus, isFalse);
      expect(container.read(toneProvider), Tone.dark);
      expect(container.read(openDayProvider), day);
    }, variant: onWindows);
  }

  testWidgets('with the focus outside, Esc lets the card go and the panel '
      'stays', (tester) async {
    final container = await _pump(tester);
    await tester.tapAt(blankOfPanel, kind: PointerDeviceKind.mouse);
    await tester.pump();
    expect(placeInFocus(tester), isNull);

    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pump();

    expect(container.read(selectedTaskProvider), isNull);
    expect(notesPanel, findsOneWidget);
  }, variant: onWindows);

  testWidgets('a held Esc closes the note and not the panel', (tester) async {
    await _pump(tester);
    await tabTo(tester, (spot: NotesSpot.note, id: 'gifts'));
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pump();
    await tabTo(tester, folderOfNotePlace);

    await tester.sendKeyDownEvent(LogicalKeyboardKey.escape);
    await tester.pump();
    final isUsed = await tester.sendKeyRepeatEvent(LogicalKeyboardKey.escape);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.escape);
    await tester.pump();

    expect(isUsed, isTrue);
    expect(notesPanel, findsOneWidget);
    expect(placeInFocus(tester), (spot: NotesSpot.folder, id: 'archive'));
  }, variant: onWindows);

  for (final place in const [
    addNotePlace,
    (spot: NotesSpot.folder, id: 'house'),
  ]) {
    testWidgets('on ${place.spot.name}, what scrolls is of the panel and moves '
        'neither the focus nor the selected card', (tester) async {
      final container = await _pump(tester);
      await tabTo(tester, place);

      for (final key in [
        LogicalKeyboardKey.arrowUp,
        LogicalKeyboardKey.arrowDown,
        LogicalKeyboardKey.arrowLeft,
        LogicalKeyboardKey.arrowRight,
        LogicalKeyboardKey.pageUp,
        LogicalKeyboardKey.pageDown,
        LogicalKeyboardKey.home,
        LogicalKeyboardKey.end,
      ]) {
        expect(await tester.sendKeyEvent(key), isTrue, reason: key.keyLabel);
        await tester.pumpAndSettle();
        expect(placeInFocus(tester), place, reason: key.keyLabel);
        expect(container.read(selectedTaskProvider), 'task0');
      }
      await pressWithShift(tester, LogicalKeyboardKey.arrowRight);
      await tester.pump();
      expect(placeInFocus(tester), place);
    }, variant: onWindows);
  }

  testWidgets('in the name of a folder, the arrows, Home and End are of the '
      'text', (tester) async {
    await _pump(tester);
    await tabTo(tester, (spot: NotesSpot.renameFolder, id: 'house'));
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pump();
    final name = tester
        .widget<EditableText>(
          find.descendant(of: notesPanel, matching: nameField),
        )
        .controller;
    expect(name.text, 'casa');

    for (final (key, caret) in [
      (LogicalKeyboardKey.home, 0),
      (LogicalKeyboardKey.arrowRight, 1),
      (LogicalKeyboardKey.end, 4),
      (LogicalKeyboardKey.arrowLeft, 3),
      (LogicalKeyboardKey.arrowUp, 0),
      (LogicalKeyboardKey.arrowDown, 4),
    ]) {
      await tester.sendKeyEvent(key);
      await tester.pump();
      expect(name.selection.isCollapsed, isTrue, reason: key.keyLabel);
      expect(name.selection.extentOffset, caret, reason: key.keyLabel);
    }
  }, variant: onWindows);
}
