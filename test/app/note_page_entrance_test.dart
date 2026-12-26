import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/notes/list/notes_prompt.dart';
import 'package:terminasks/ui/notes/state/notes_panel_provider.dart';

import '../support/input/click_on.dart';
import '../support/motion/reduce_motion.dart';
import '../support/motion/seen_through_fades.dart';
import '../support/platform/on_windows.dart';
import '../support/pump/pump_note_page.dart';
import '../support/pump/pump_notes.dart';
import '../support/pump/pump_notes_list.dart';
import '../support/pump/pump_open_note.dart';

const Duration _time = Duration(milliseconds: 200);
const Duration _last = Duration(milliseconds: 10);
const Curve _glide = Cubic(0.16, 1, 0.3, 1);

/// Expects [part], whose place starts at [left], to come from [from] px of it
/// in 200 ms.
Future<void> _expectEntrance(
  WidgetTester tester,
  Finder part, {
  required double left,
  required double from,
}) async {
  void expectAt(double way) {
    final gone = _glide.transform(way);
    expect(
      tester.getTopLeft(part).dx,
      moreOrLessEquals(left + from * (1 - gone), epsilon: 0.01),
    );
    expect(
      seenThroughFades(tester, part),
      moreOrLessEquals(gone, epsilon: .001),
    );
  }

  expectAt(0);
  await tester.pump(_time * 0.5);
  expectAt(0.5);
  await tester.pump(_time * 0.5 - _last);
  expectAt(0.95);
  await tester.pump(_last);
  expectAt(1);
}

void main() {
  testWidgets('a note comes from 10 px at the right, and the head stays', (
    tester,
  ) async {
    await pumpNotes(tester);

    await clickOn(tester, listPart('note:gifts', 'name'));
    await tester.pump();

    expect(seenThroughFades(tester, titleOfNote), 1);
    await _expectEntrance(tester, noteTextPlace, left: 1441, from: 10);
  }, variant: onWindows);

  testWidgets('the list comes back from 10 px at the left', (tester) async {
    await pumpOpenNote(tester);

    await clickOn(tester, find.text('‹'));
    await tester.pump();

    expect(seenThroughFades(tester, titleOfList), 1);
    await _expectEntrance(tester, listPart('list'), left: 1441, from: -10);
  }, variant: onWindows);

  testWidgets('the panel that opens on a note only has its own movement', (
    tester,
  ) async {
    await pumpOpenNote(tester);
    await clickOn(tester, notesButton);
    await tester.pump();

    await clickOn(tester, notesButton);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(
      seenThroughFades(tester, noteTextPlace),
      seenThroughFades(tester, notesPanel),
    );
    final panel = tester.getTopLeft(notesPanel).dx;
    expect(tester.getTopLeft(noteTextPlace).dx, panel + 1);
    await tester.pumpAndSettle();
  }, variant: onWindows);

  testWidgets('with motion reduced, each one is there in the next frame', (
    tester,
  ) async {
    reduceMotion(tester);
    await pumpNotes(tester);

    await clickOn(tester, listPart('note:gifts', 'name'));
    await tester.pump();
    expect(tester.getTopLeft(noteTextPlace).dx, 1441);
    expect(seenThroughFades(tester, noteTextPlace), 1);

    await clickOn(tester, find.text('‹'));
    await tester.pump();
    expect(tester.getTopLeft(listPart('list')).dx, 1441);
    expect(seenThroughFades(tester, listPart('list')), 1);
  }, variant: onWindows);

  for (final (name, prompt, part) in const [
    ('the question', AskingAboutNote('gifts'), 'question'),
    ('the field of a name', NamingFolder(), 'fresh'),
  ]) {
    testWidgets('a note that opens leaves $name of the list behind', (
      tester,
    ) async {
      final container = await pumpNotes(tester);
      final panel = container.read(notesPanelProvider.notifier)..ask(prompt);
      await tester.pump();
      expect(listPart(part), findsOneWidget);

      panel.openNote('recipes');
      await tester.pumpAndSettle();
      await clickOn(tester, find.text('‹'));
      await tester.pumpAndSettle();

      expect(listPart(part), findsNothing);
    }, variant: onWindows);
  }
}
