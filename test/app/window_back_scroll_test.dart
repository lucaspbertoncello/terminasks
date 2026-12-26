import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/tasks/task_status.dart';
import 'package:terminasks/ui/notes/focus/notes_place.dart';
import 'package:terminasks/ui/notes/list/notes_list.dart';

import '../support/input/has_focus.dart';
import '../support/input/press_character.dart';
import '../support/input/press_tab.dart';
import '../support/input/turn_wheel.dart';
import '../support/look/notes_scene.dart';
import '../support/notes/notes_places.dart';
import '../support/platform/on_windows.dart';
import '../support/platform/window_visibility.dart';
import '../support/pump/pump_cards.dart';
import '../support/pump/pump_day.dart';
import '../support/pump/pump_notes.dart';
import '../support/tasks/tasks_in_a_row.dart';

const Size _smallest = Size(980, 640);

/// Shows a column with many more cards than it has room for.
Future<ScrollPosition> _pumpColumn(WidgetTester tester) async {
  await pumpDay(
    tester,
    tasks: tasksInARow(TaskStatus.todo, 12),
    physicalSize: _smallest,
  );
  final position = Scrollable.of(tester.element(cardPart('task0'))).position;
  expect(position.maxScrollExtent, greaterThan(500));
  return position;
}

/// Takes the focus from the window, which stays in sight, and gives it back.
Future<void> _leaveAndComeBack(WidgetTester tester) async {
  final focused = FocusManager.instance.primaryFocus;
  await loseWindow(tester);
  expect(FocusManager.instance.primaryFocus, isNot(focused));
  showWindow(tester);
  await tester.pumpAndSettle();
  expect(FocusManager.instance.primaryFocus, focused);
}

/// Whether some of [part] is in sight in what [position] scrolls.
bool _isSeen(WidgetTester tester, Finder part, ScrollPosition position) {
  final room = tester.getRect(
    find.byWidget(position.context.storageContext.widget),
  );
  final rect = tester.getRect(part);
  return rect.top >= room.top && rect.bottom <= room.bottom;
}

void main() {
  for (final (name, reach, next) in [
    // The keys of the cursor scroll by themselves, and ask for the focus
    // quietly.
    (
      'a card that j selected',
      (WidgetTester tester) => pressCharacter(tester, 'j'),
      'task1',
    ),
    (
      'a card that got the focus from Tab',
      (WidgetTester tester) => _tabToCard(tester, 'task0'),
      'task1',
    ),
  ]) {
    testWidgets(
      'the column stays where the wheel left it when the window comes '
      'back to $name',
      (tester) async {
        final position = await _pumpColumn(tester);
        await reach(tester);
        await tester.pumpAndSettle();
        expect(hasFocus(tester, cardPart('task0')), isTrue);
        expect(position.pixels, 0);
        await turnWheel(
          tester,
          tester.getCenter(cardPart('task0')),
          const Offset(0, 400),
        );
        expect(position.pixels, 400);

        await _leaveAndComeBack(tester);
        expect(hasFocus(tester, cardPart('task0')), isTrue);
        expect(position.pixels, 400);
        // Nor the second time.
        await _leaveAndComeBack(tester);
        expect(position.pixels, 400);

        // The next key scrolls.
        await pressCharacter(tester, 'j');
        await tester.pumpAndSettle();
        expect(hasFocus(tester, cardPart(next)), isTrue);
        expect(_isSeen(tester, cardPart(next), position), isTrue);
      },
      variant: onWindows,
    );
  }

  testWidgets('after it comes back, Tab scrolls to the card with what gets the '
      'focus', (tester) async {
    final position = await _pumpColumn(tester);
    await _tabToCard(tester, 'task0');
    await turnWheel(
      tester,
      tester.getCenter(cardPart('task0')),
      const Offset(0, 400),
    );
    await _leaveAndComeBack(tester);
    expect(position.pixels, 400);

    // To the box of the same card.
    final card = FocusManager.instance.primaryFocus;
    await pressTab(tester);
    await tester.pumpAndSettle();

    expect(FocusManager.instance.primaryFocus, isNot(card));
    expect(_isSeen(tester, cardPart('task0'), position), isTrue);
  }, variant: onWindows);

  testWidgets('the list of the notes stays where the wheel left it, and the '
      'next key scrolls to the next row', (tester) async {
    await pumpNotes(tester, book: notesScene().many, physicalSize: _smallest);
    final position = tester
        .widget<NotesList>(find.byType(NotesList))
        .controller
        .position;
    final folder = notesScene().many.folders.first.id;
    await tabTo(tester, (spot: NotesSpot.folder, id: folder));
    expect(position.pixels, 0);
    await turnWheel(
      tester,
      tester.getCenter(find.byType(NotesList)),
      const Offset(0, 100),
    );
    expect(position.pixels, 100);

    await _leaveAndComeBack(tester);
    expect(position.pixels, 100);
    await _leaveAndComeBack(tester);
    expect(position.pixels, 100);

    await pressTab(tester);
    await tester.pumpAndSettle();
    expect(position.pixels, lessThan(100));
    final focused = FocusManager.instance.primaryFocus!.rect;
    final list = tester.getRect(find.byType(NotesList));
    expect(focused.top, greaterThanOrEqualTo(list.top));
  }, variant: onWindows);
}

/// Tab until the card of [id] has the focus.
Future<void> _tabToCard(WidgetTester tester, String id) async {
  for (var tab = 0; tab < 40 && !hasFocus(tester, cardPart(id)); tab++) {
    await pressTab(tester);
  }
  await tester.pumpAndSettle();
  expect(hasFocus(tester, cardPart(id)), isTrue);
}
