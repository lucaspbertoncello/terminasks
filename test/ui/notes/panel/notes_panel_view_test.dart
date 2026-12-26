import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/notes/book/note_book.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/board/day/today_provider.dart';
import 'package:terminasks/ui/notes/list/notes_list.dart';
import 'package:terminasks/ui/notes/state/notes_panel_provider.dart';
import 'package:terminasks/ui/notes/state/saved_book_provider.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';

import '../../../support/input/click_on.dart';
import '../../../support/look/notes_scene.dart';
import '../../../support/pixels/style_of.dart';
import '../../../support/pump/pump_notes.dart';
import '../../../support/pump/pump_notes_list.dart';

const String _failure = 'não deu para ler as notas agora.';

final Finder _titleOfList = find.text('─ notas', findRichText: true);
final Finder _titleOfNote = find.text('─ nota', findRichText: true);
final Finder _back = find.byKey(const ValueKey('back'));

/// Puts [answer] in the place of what is read from the database.
Override _bookFrom(Stream<NoteBook> answer) {
  return savedBookProvider.overrideWith((_) => answer);
}

void main() {
  testWidgets('a click on a note shows it in place of the list, and ‹ goes '
      'back to the list', (tester) async {
    await pumpNotes(tester);
    expect(_titleOfList, findsOneWidget);
    expect(_back, findsNothing);

    await clickOn(tester, listPart('note:gifts', 'name'));
    await tester.pump();
    expect(_titleOfNote, findsOneWidget);
    expect(find.byType(NotesList), findsNothing);
    expect(find.text('+ nota'), findsNothing);

    await clickOn(tester, _back);
    await tester.pump();
    expect(_titleOfList, findsOneWidget);
    expect(listPart('note:gifts'), findsOneWidget);
  });

  testWidgets('a note that is not in the book gives place to the list', (
    tester,
  ) async {
    final container = await pumpNotes(tester);

    container.read(notesPanelProvider.notifier).openNote('gone');
    await tester.pump();

    expect(_titleOfList, findsOneWidget);
    expect(listPart('note:gifts'), findsOneWidget);
  });

  testWidgets('a click on a folder hides its notes, and another shows them', (
    tester,
  ) async {
    await pumpNotes(tester);

    await clickOn(tester, listPart('folder:house', 'name').first);
    await tester.pump();
    expect(listPart('note:moving'), findsNothing);
    expect(listPart('note:route'), findsOneWidget);

    await clickOn(tester, listPart('folder:house', 'name').first);
    await tester.pump();
    expect(listPart('note:moving'), findsOneWidget);
  });

  testWidgets('+ pasta opens the field of the name, and Esc closes it', (
    tester,
  ) async {
    await pumpNotes(tester);

    await clickOn(tester, find.text('+ pasta'));
    await tester.pump();
    expect(listPart('fresh', 'field'), findsOneWidget);

    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pump();
    expect(listPart('fresh'), findsNothing);
  });

  testWidgets('while the book loads the list is empty, and says nothing', (
    tester,
  ) async {
    final answer = Completer<NoteBook>().future;
    await pumpNotes(tester, overrides: [_bookFrom(answer.asStream())]);

    final said = tester.widgetList<RichText>(
      find.descendant(of: notesPanel, matching: find.byType(RichText)),
    );
    expect(
      [for (final text in said) text.text.toPlainText()],
      ['─ notas', '+ nota', '+ pasta', '×'],
    );
  });

  for (final tone in Tone.values) {
    testWidgets('a book that cannot be read says so in place of the list, in '
        '${tone.code}', (tester) async {
      await pumpNotes(
        tester,
        tone: tone,
        overrides: [_bookFrom(Stream.error(StateError('unread')))],
      );

      final style = styleOf(tester, _failure);
      expect(style?.color, clayPalette(tone).fg3);
      expect(style?.fontSize, 15);
      // Where the list says that there are no notes.
      expect(tester.getTopLeft(find.text(_failure)), const Offset(1461, 123));
      expect(_titleOfList, findsOneWidget);
    });
  }

  for (final (before, isFailed) in [('loads', false), ('failed', true)]) {
    testWidgets('a book that $before gives place to one that does not fit, '
        'with its scrollbar', (tester) async {
      final answers = StreamController<NoteBook>();
      addTearDown(() => unawaited(answers.close()));
      if (isFailed) {
        answers.addError(StateError('unread'));
      }
      final many = notesScene().many;
      await pumpNotes(
        tester,
        physicalSize: const Size(980, 640),
        overrides: [_bookFrom(answers.stream)],
      );
      expect(find.text(_failure), isFailed ? findsOneWidget : findsNothing);
      expect(find.byType(NotesList), findsNothing);

      answers.add(many);
      await tester.pump();
      await tester.pump();

      expect(tester.takeException(), isNull);
      expect(find.text(_failure), findsNothing);
      expect(listPart('note:${many.loose.first.id}'), findsOneWidget);
      final bar = find.descendant(
        of: notesPanel,
        matching: find.byKey(const ValueKey('scrollbar')),
      );
      expect(tester.getSize(bar).isEmpty, isFalse);
    });
  }

  testWidgets('when the day turns, hoje becomes the date', (tester) async {
    final container = await pumpNotes(tester);
    Finder dateOf(String date) => find.descendant(
      of: listPart('note:moving', 'side'),
      matching: find.text(date),
    );
    expect(dateOf('hoje'), findsOneWidget);

    container.read(todayProvider.notifier).turnTo(Day(2026, 12, 25));
    await tester.pump();

    expect(dateOf('24/12'), findsOneWidget);
  });
}
