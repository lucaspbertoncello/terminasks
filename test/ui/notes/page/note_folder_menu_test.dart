import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/fakes/fake_note_page_actions.dart';
import '../../../support/input/click_on.dart';
import '../../../support/input/has_focus.dart';
import '../../../support/input/press_with_shift.dart';
import '../../../support/look/notes_scene.dart';
import '../../../support/platform/on_windows.dart';
import '../../../support/pump/pump_choice_list.dart';
import '../../../support/pump/pump_note_page.dart';

/// Shows the page of the note [id] and opens the list of the folders by the
/// keyboard.
Future<FakeNotePageActions> _open(
  WidgetTester tester, {
  String id = 'moving',
}) async {
  final actions = FakeNotePageActions();
  await pumpNotePage(tester, notePageOf(id: id, actions: actions));
  await clickOn(tester, noteFolder);
  await tester.pumpAndSettle();
  expect(noteFolderList, findsOneWidget);
  return actions;
}

/// What the lines of the list say, without the marks.
List<String?> _names(WidgetTester tester) {
  return [
    for (final text in tester.widgetList<Text>(
      find.descendant(of: noteFolderList, matching: find.byType(Text)),
    ))
      if (!(text.data ?? '').startsWith('(')) text.data,
  ];
}

void main() {
  for (final (id, says, chosen) in [
    ('moving', 'pasta: casa', 2),
    ('gifts', 'pasta: raiz', 0),
  ]) {
    testWidgets('the button says $says, and the list opens with the focus on '
        'it', (tester) async {
      await _open(tester, id: id);

      expect(find.text(says), findsOneWidget);
      expect(_names(tester), ['raiz', 'arquivo/', 'casa/', 'viagem de julho/']);
      expect(find.text('(•)'), findsOneWidget);
      expect(focusedChoice(tester), chosen);
    }, variant: onWindows);
  }

  for (final (steps, call) in [
    (1, 'move trip'),
    (2, 'move null'),
    (3, 'move archive'),
  ]) {
    testWidgets('$steps arrows and Enter ask to $call, close the list and give '
        'the focus to the button', (tester) async {
      final actions = await _open(tester);

      for (var step = 0; step < steps; step++) {
        await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
        await tester.pump();
      }
      expect(actions.calls, isEmpty);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();

      expect(actions.calls, [call]);
      expect(noteFolderList, findsNothing);
      expect(hasFocus(tester, noteFolder), isTrue);
    }, variant: onWindows);
  }

  testWidgets('a click on a folder asks to move to it', (tester) async {
    final actions = await _open(tester);

    await clickOn(tester, choiceAt(1));
    await tester.pump();

    expect(actions.calls, ['move archive']);
    expect(noteFolderList, findsNothing);
    expect(hasFocus(tester, noteFolder), isTrue);
  }, variant: onWindows);

  testWidgets('the folder where it already is moves nothing', (tester) async {
    final actions = await _open(tester);

    await tester.sendKeyEvent(LogicalKeyboardKey.space);
    await tester.pump();

    expect(actions.calls, isEmpty);
    expect(noteFolderList, findsNothing);
    expect(hasFocus(tester, noteFolder), isTrue);
  }, variant: onWindows);

  for (final (name, press) in [
    ('Esc', (WidgetTester it) => it.sendKeyEvent(LogicalKeyboardKey.escape)),
    ('Tab', (WidgetTester it) => it.sendKeyEvent(LogicalKeyboardKey.tab)),
    (
      'Shift+Tab',
      (WidgetTester it) => pressWithShift(it, LogicalKeyboardKey.tab),
    ),
    ('the button', (WidgetTester it) => clickOn(it, noteFolder)),
    (
      'another size of the window',
      (WidgetTester it) async => it.view.physicalSize = const Size(1600, 900),
    ),
  ]) {
    testWidgets('$name closes the list and gives the focus to the button', (
      tester,
    ) async {
      final actions = await _open(tester);

      await press(tester);
      await tester.pump();

      expect(noteFolderList, findsNothing);
      expect(actions.calls, isEmpty);
      expect(hasFocus(tester, noteFolder), isTrue);
    }, variant: onWindows);
  }

  testWidgets('a click outside closes it and counts', (tester) async {
    final actions = await _open(tester);

    await clickOn(tester, noteDelete);
    await tester.pump();

    expect(noteFolderList, findsNothing);
    expect(actions.calls, ['ask true']);
    expect(hasFocus(tester, noteFolder), isFalse);
  }, variant: onWindows);

  testWidgets('a click on nothing outside leaves the focus with nobody', (
    tester,
  ) async {
    await _open(tester);

    await tester.tapAt(const Offset(200, 300), kind: PointerDeviceKind.mouse);
    await tester.pump();

    expect(noteFolderList, findsNothing);
    expect(hasFocus(tester, noteFolder), isFalse);
  }, variant: onWindows);

  testWidgets('of 15 folders, the last one is in sight as the list opens', (
    tester,
  ) async {
    final many = notesScene().many;
    final last = many.folders.last;
    await pumpNotePage(
      tester,
      notePageOf(book: bookOf(many.folders, folderId: last.id)),
    );

    await clickOn(tester, noteFolder);
    await tester.pumpAndSettle();

    final line = tester.getRect(choiceAt(many.folders.length));
    final list = tester.getRect(noteFolderList).deflate(1);
    expect(focusedChoice(tester), many.folders.length);
    expect(line.top, greaterThanOrEqualTo(list.top));
    expect(line.bottom, lessThanOrEqualTo(list.bottom));
  }, variant: onWindows);

  testWidgets('the screen reader hears the folder, and whether the list is '
      'open', (tester) async {
    await pumpNotePage(tester, notePageOf());
    expect(
      tester.getSemantics(noteFolder),
      isSemantics(
        label: 'pasta: casa',
        isButton: true,
        hasExpandedState: true,
        isExpanded: false,
      ),
    );

    await clickOn(tester, noteFolder);
    await tester.pumpAndSettle();
    expect(tester.getSemantics(noteFolder), isSemantics(isExpanded: true));
  }, variant: onWindows);
}
