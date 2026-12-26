import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/notes/book/note.dart';
import 'package:terminasks/domain/notes/book/note_book.dart';
import 'package:terminasks/domain/notes/book/note_folder.dart';

import '../../../../support/look/today_scene.dart';
import '../../../../support/pump/form_body_rect.dart';
import '../../../../support/pump/pump_task_form.dart';

Finder get _list => find.byKey(const ValueKey('notePicker'));

/// The line [index] of the list of notes.
Finder _option(int index) =>
    find.descendant(of: _list, matching: find.byKey(ValueKey('option:$index')));

/// Thirty loose notes with names that no list holds.
NoteBook _longNames() {
  final at = todayScene().now;
  return NoteBook(
    folders: const [],
    notes: [
      for (var i = 0; i < 30; i++)
        Note(
          id: 'n$i',
          title: '${'$i'.padLeft(2, '0')} ${'w' * 57}',
          folderId: null,
          createdAt: at,
          changedAt: at,
        ),
    ],
  );
}

void main() {
  testWidgets('many notes scroll, and a name larger than the list is cut '
      'inside the fields', (tester) async {
    await pumpTaskForm(tester, book: AsyncData(_longNames()));

    await clickOnForm(tester, 'noteField');

    final fields = tester.getRect(formPart('descriptionField'));
    final button = tester.getRect(formPart('noteField'));
    final list = tester.getRect(_list);
    expect(list.left, button.left);
    expect(list.top, button.bottom + 6);
    expect(list.right, moreOrLessEquals(fields.right, epsilon: 0.5));
    expect(list.height, 260);
    expect(tester.getSize(_option(1)).width, lessThan(list.width));
    expect(tester.takeException(), isNull);
  });

  testWidgets('with the body scrolling, the list ends where the fields do, '
      'left of the bar', (tester) async {
    await pumpTaskForm(
      tester,
      book: AsyncData(_longNames()),
      physicalSize: const Size(980, 640),
    );
    // The body scrolls, so the bar takes its room from the fields.
    expect(
      tester.getRect(formPart('form')).right - formBodyRect(tester).right,
      greaterThan(10),
    );

    await clickOnForm(tester, 'noteField');

    final fields = tester.getRect(formPart('descriptionField'));
    expect(
      tester.getRect(_list).right,
      moreOrLessEquals(fields.right, epsilon: 0.5),
    );
  });

  testWidgets('a long name of folder leaves the line inside the list', (
    tester,
  ) async {
    final book = todayScene().book;
    final folder = book.folders.last;
    final long = NoteFolder(
      id: folder.id,
      name: 'm' * 60,
      createdAt: folder.createdAt,
    );
    await pumpTaskForm(
      tester,
      book: AsyncData(
        NoteBook(folders: [long], notes: book.notesOf(folder.id)),
      ),
    );

    await clickOnForm(tester, 'noteField');

    expect(tester.takeException(), isNull);
  });
}
