import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/notes/book/note_book.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/domain/tasks/task_status.dart';
import 'package:terminasks/ui/board/columns/board_provider.dart';
import 'package:terminasks/ui/board/focus/card_focus_provider.dart';
import 'package:terminasks/ui/board/selection/selected_task_provider.dart';
import 'package:terminasks/ui/notes/focus/notes_place.dart';
import 'package:terminasks/ui/notes/state/notes_panel_provider.dart';
import 'package:terminasks/ui/notes/state/saved_book_provider.dart';
import 'package:terminasks/ui/tone/tone_provider.dart';

import '../support/input/click_on.dart';
import '../support/input/has_focus.dart';
import '../support/input/is_with_frame.dart';
import '../support/input/press_character.dart';
import '../support/input/press_tone_key.dart';
import '../support/notes/notes_places.dart';
import '../support/platform/on_windows.dart';
import '../support/pump/pump_cards.dart';
import '../support/pump/pump_layers.dart';
import '../support/pump/pump_notes.dart';
import '../support/pump/pump_shell.dart';
import '../support/tasks/tasks_in_a_row.dart';

/// A way to open the panel or to close it, as a person does.
typedef _Way = Future<void> Function(WidgetTester tester);

Future<void> _pressB(WidgetTester tester) => pressCharacter(tester, 'b');

Future<void> _clickOnButton(WidgetTester tester) {
  return clickOn(tester, notesButton);
}

const Map<String, _Way> _waysIn = {'b': _pressB, 'the button': _clickOnButton};

final Map<String, _Way> _waysOut = {
  'Esc': (tester) => tester.sendKeyEvent(LogicalKeyboardKey.escape),
  '×': (tester) => clickOn(tester, find.text('×').first),
  'the button': _clickOnButton,
  'b from the board': (tester) async {
    await tester.tapAt(blankOfPanel, kind: PointerDeviceKind.mouse);
    await tester.pump();
    await _pressB(tester);
  },
};

/// Shows the app with two tasks, selects the first by the keyboard, and opens
/// the panel.
Future<ProviderContainer> _pumpOverCard(WidgetTester tester) async {
  final container = await pumpNotes(
    tester,
    tasks: tasksInARow(TaskStatus.todo, 2),
    isOpen: false,
  );
  await pressCharacter(tester, 'j');
  await tester.pump();
  expect(hasFocus(tester, cardPart('task0')), isTrue);
  await _pressB(tester);
  await settleLayer(tester);
  return container;
}

void main() {
  for (final MapEntry(key: name, value: open) in _waysIn.entries) {
    testWidgets('opened by $name, it has the focus on + nota, also with no '
        'note', (tester) async {
      await pumpNotes(tester, book: NoteBook.empty, isOpen: false);

      await open(tester);
      await tester.pump();

      expect(placeInFocus(tester), addNotePlace);
    }, variant: onWindows);
  }

  testWidgets('it opens on + nota while the tasks and the notes load', (
    tester,
  ) async {
    await pumpShell(
      tester,
      overrides: [
        boardProvider.overrideWithValue(const AsyncLoading()),
        savedBookProvider.overrideWith(
          (_) => Completer<NoteBook>().future.asStream(),
        ),
      ],
    );
    final container = tester.container();
    expect(container.read(boardProvider).isLoading, isTrue);
    expect(container.read(savedBookProvider).isLoading, isTrue);

    await _pressB(tester);
    // The focus of the panel is what keeps the keys from the board already.
    expect(await pressCharacter(tester, 'c'), isFalse);
    await tester.pump();

    expect(placeInFocus(tester), addNotePlace);
    expect(container.read(toneProvider), Tone.dark);
    await settleLayer(tester);
  }, variant: onWindows);

  for (final MapEntry(key: name, value: close) in _waysOut.entries) {
    testWidgets('closed by $name, the focus goes to the selected card, whose '
        'column stays where it is', (tester) async {
      final container = await _pumpOverCard(tester);
      expect(container.read(selectedTaskProvider), 'task0');
      expect(hasFocus(tester, cardPart('task0')), isFalse);

      await close(tester);
      await tester.pump();

      expect(notesPanel, findsNothing);
      expect(hasFocus(tester, cardPart('task0')), isTrue);
      expect(container.read(cardFocusProvider('task0')).isQuiet, isTrue);
    }, variant: onWindows);

    testWidgets('closed by $name with no card selected, the focus stays with '
        'the app, and the keys work', (tester) async {
      final container = await _pumpOverCard(tester);
      expect(placeInFocus(tester), addNotePlace);
      container.read(selectedTaskProvider.notifier).clear();

      await close(tester);
      await tester.pump();

      expect(notesPanel, findsNothing);
      expect(container.read(selectedTaskProvider), isNull);
      expect(isWithFrame(), isTrue);
      expect(await pressToneKey(tester), isTrue);
    }, variant: onWindows);
  }

  for (final (name, leave, placeAfterIt) in [
    ('closed', (NotesPanelNotifier panel) => panel.close(), null),
    (
      'gone to a note',
      (NotesPanelNotifier panel) => panel.openNote('gifts'),
      titlePlace,
    ),
  ]) {
    testWidgets('$name with the name of a folder being written, it does not '
        'select the card that had the focus', (tester) async {
      final container = await _pumpOverCard(tester);
      container.read(selectedTaskProvider.notifier).clear();
      await tabTo(tester, addFolderPlace);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();
      expect(placeInFocus(tester)?.spot, NotesSpot.folderName);

      leave(container.read(notesPanelProvider.notifier));
      await tester.pump();

      expect(container.read(selectedTaskProvider), isNull);
      expect(placeInFocus(tester), placeAfterIt);
      expect(isWithFrame(), placeAfterIt == null);
    }, variant: onWindows);
  }

  testWidgets('the form opens over it with the focus in it, and closed gives '
      'the focus to its own button', (tester) async {
    await pumpNotes(tester);
    expect(placeInFocus(tester), addNotePlace);

    await openNewTask(tester);
    expect(hasFocus(tester, formBox), isTrue);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await settleLayer(tester);

    expect(formBox, findsNothing);
    expect(notesPanel, findsOneWidget);
    expect(hasFocus(tester, newTaskButton), isTrue);
  }, variant: onWindows);
}
