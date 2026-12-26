import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/notes/book/note_book.dart';
import 'package:terminasks/ui/notes/focus/notes_place.dart';
import 'package:terminasks/ui/notes/list/notes_list.dart';
import 'package:terminasks/ui/notes/state/notes_panel_provider.dart';

import '../support/input/click_on.dart';
import '../support/input/press_with_control.dart';
import '../support/input/press_with_shift.dart';
import '../support/look/notes_scene.dart';
import '../support/notes/notes_places.dart';
import '../support/platform/on_windows.dart';
import '../support/pump/pump_notes.dart';
import '../support/pump/pump_scroll_keys.dart';

final NoteBook _many = notesScene().many;

/// The first row and the last one.
final NotesPlace _first = (spot: NotesSpot.folder, id: _many.folders.first.id);
final NotesPlace _last = (spot: NotesSpot.note, id: _many.loose.last.id);

/// Shows the panel in the smallest window, with more notes than it has room for,
/// and gives what the list is scrolled by.
Future<ScrollPosition> _pump(WidgetTester tester) async {
  await pumpNotes(tester, book: _many, physicalSize: const Size(980, 640));
  final scroll = tester
      .widget<NotesList>(find.byType(NotesList))
      .controller
      .position;
  expect(scroll.maxScrollExtent, greaterThan(100));
  return scroll;
}

/// Expects what has the focus to be seen whole, between the head of the panel
/// and the status bar.
void _expectInSight(WidgetTester tester) {
  final focused = FocusManager.instance.primaryFocus!.rect;
  final list = tester.getRect(find.byType(NotesList));
  expect(focused.top, greaterThanOrEqualTo(list.top));
  expect(focused.bottom, lessThanOrEqualTo(list.bottom));
}

void main() {
  testWidgets('on a row, the keys scroll the list and leave the focus there', (
    tester,
  ) async {
    final scroll = await _pump(tester);
    await tabTo(tester, _first);
    expect(scroll.pixels, 0);

    await pressAndRest(tester, LogicalKeyboardKey.arrowDown);
    expect(scroll.pixels, 40);
    await pressAndRest(tester, LogicalKeyboardKey.end);
    expect(scroll.pixels, scroll.maxScrollExtent);
    await pressAndRest(tester, LogicalKeyboardKey.home);
    expect(scroll.pixels, 0);
    expect(placeInFocus(tester), _first);
  }, variant: onWindows);

  testWidgets(
    'Ctrl+End and Ctrl+Home scroll too, and Ctrl+Page Down does not',
    (tester) async {
      final scroll = await _pump(tester);
      await tabTo(tester, _first);

      await pressWithControl(tester, LogicalKeyboardKey.pageDown);
      await tester.pumpAndSettle();
      expect(scroll.pixels, 0);
      await pressWithControl(tester, LogicalKeyboardKey.end);
      await tester.pumpAndSettle();
      expect(scroll.pixels, scroll.maxScrollExtent);
      await pressWithControl(tester, LogicalKeyboardKey.home);
      await tester.pumpAndSettle();
      expect(scroll.pixels, 0);
    },
    variant: onWindows,
  );

  for (final (name, modifier) in [
    ('Alt', LogicalKeyboardKey.altLeft),
    ('the key of Windows', LogicalKeyboardKey.metaLeft),
  ]) {
    testWidgets('with $name nothing scrolls, not even to an end', (
      tester,
    ) async {
      final scroll = await _pump(tester);
      await tabTo(tester, _first);
      scroll.jumpTo(17);
      await tester.pump();

      await tester.sendKeyDownEvent(modifier);
      for (final key in [
        LogicalKeyboardKey.home,
        LogicalKeyboardKey.end,
        LogicalKeyboardKey.arrowDown,
        LogicalKeyboardKey.pageDown,
      ]) {
        await pressAndRest(tester, key);
        expect(scroll.pixels, 17, reason: key.keyLabel);
      }
      await tester.sendKeyUpEvent(modifier);
      expect(placeInFocus(tester), _first);
    }, variant: onWindows);
  }

  testWidgets('in the head nothing scrolls, and on a row Space is of its '
      'button', (tester) async {
    final scroll = await _pump(tester);
    expect(placeInFocus(tester), addNotePlace);
    await pressAndRest(tester, LogicalKeyboardKey.end);
    expect(scroll.pixels, 0);

    await tabTo(tester, _first);
    await pressAndRest(tester, LogicalKeyboardKey.space);
    expect(scroll.pixels, 0);
    expect(tester.container().read(notesPanelProvider).foldedFolders, {
      _first.id,
    });
  }, variant: onWindows);

  testWidgets('what gets the focus by Tab after the list was scrolled is in '
      'sight', (tester) async {
    final scroll = await _pump(tester);
    await tabTo(tester, _first);
    await pressAndRest(tester, LogicalKeyboardKey.end);

    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();

    expect(placeInFocus(tester), (spot: NotesSpot.addNoteIn, id: _first.id));
    _expectInSight(tester);
    expect(scroll.pixels, lessThan(scroll.maxScrollExtent));
  }, variant: onWindows);

  testWidgets('Shift+Tab from the bar at the top shows the last row', (
    tester,
  ) async {
    final scroll = await _pump(tester);
    // Tab from the very start is in the bar at the top.
    await tester.tapAt(const Offset(200, 600));
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    expect(placeInFocus(tester), isNull);
    expect(scroll.pixels, 0);

    await pressWithShift(tester, LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();

    expect(placeInFocus(tester), _last);
    _expectInSight(tester);
  }, variant: onWindows);

  testWidgets('what is given the focus is shown whole, and a click scrolls '
      'nothing', (tester) async {
    final scroll = await _pump(tester);

    notesFocusOf(tester).give(_last);
    await tester.pumpAndSettle();
    expect(placeInFocus(tester), _last);
    _expectInSight(tester);

    scroll.jumpTo(17);
    await tester.pump();
    await clickOn(tester, find.text(_many.folders.first.name));
    await tester.pumpAndSettle();
    expect(tester.container().read(notesPanelProvider).foldedFolders, {
      _first.id,
    });
    expect(scroll.pixels, 17);
  }, variant: onWindows);

  testWidgets('what is given the focus is shown also after a click of the '
      'mouse', (tester) async {
    await _pump(tester);
    await clickOn(tester, find.byKey(const ValueKey('heading')));

    notesFocusOf(tester).give(_last);
    await tester.pumpAndSettle();

    expect(placeInFocus(tester), _last);
    _expectInSight(tester);
  }, variant: onWindows);
}
