import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/notes/book/note.dart';
import 'package:terminasks/domain/notes/book/note_book.dart';
import 'package:terminasks/domain/notes/notice/note_notices.dart';

import '../../../../support/look/today_scene.dart';
import '../../../../support/pump/pump_task_form.dart';

const String _hint = 'para quando a descrição não basta';

void main() {
  testWidgets('without a note the line offers nenhuma and says what a note is '
      'for', (tester) async {
    await pumpTaskForm(tester);

    expect(find.text('nota:'), findsOneWidget);
    expect(find.text('nenhuma'), findsOneWidget);
    expect(find.text(_hint), findsOneWidget);
    expect(formPart('openNote'), findsNothing);
  });

  testWidgets('with a note it shows its title and offers to open it', (
    tester,
  ) async {
    final shown = await pumpTaskForm(
      tester,
      form: formWithNote((id: 'moving', isNew: false)),
    );

    expect(find.text('mudança'), findsOneWidget);
    expect(find.text(_hint), findsNothing);
    await clickOnForm(tester, 'openNote');
    expect(shown.log, ['openNote']);
  });

  testWidgets('a note to be created says so, with nothing after it', (
    tester,
  ) async {
    await pumpTaskForm(tester, form: formWithNote((id: 'x', isNew: true)));

    expect(find.text('será criada ao salvar'), findsOneWidget);
    expect(find.text(_hint), findsNothing);
    expect(formPart('openNote'), findsNothing);
  });

  testWidgets('a note that the book does not have counts as none', (
    tester,
  ) async {
    await pumpTaskForm(tester, form: formWithNote((id: 'gone', isNew: false)));

    expect(find.text('nenhuma'), findsOneWidget);
    expect(find.text(_hint), findsOneWidget);
    expect(formPart('openNote'), findsNothing);
  });

  testWidgets('while the book is not read the line has only its name', (
    tester,
  ) async {
    await pumpTaskForm(
      tester,
      form: formWithNote((id: 'moving', isNew: false)),
      book: const AsyncLoading(),
    );

    expect(find.text('nota:'), findsOneWidget);
    expect(formPart('noteField'), findsNothing);
    expect(formPart('openNote'), findsNothing);
    expect(find.text(_hint), findsNothing);
  });

  testWidgets('a book that cannot be read is told in the place of the '
      'button', (tester) async {
    await pumpTaskForm(
      tester,
      book: AsyncError(StateError('unread'), StackTrace.empty),
    );

    expect(find.text(notesReadFailureText), findsOneWidget);
    expect(formPart('noteField'), findsNothing);
    expect(find.text(_hint), findsNothing);
  });

  testWidgets('a long title is cut, and the line stays between the sides of '
      'the fields', (tester) async {
    final title = 'm' * 60;
    final at = todayScene().now;
    final book = NoteBook(
      folders: const [],
      notes: [
        Note(
          id: 'long',
          title: title,
          folderId: null,
          createdAt: at,
          changedAt: at,
        ),
      ],
    );
    await pumpTaskForm(
      tester,
      form: formWithNote((id: 'long', isNew: false)),
      book: AsyncData(book),
    );

    final field = tester.getRect(formPart('descriptionField'));
    final open = tester.getRect(formPart('openNote'));
    expect(open.right, moreOrLessEquals(field.right, epsilon: 1));
    expect(tester.getRect(formPart('noteField')).right, lessThan(open.left));
    expect(tester.takeException(), isNull);
  });
}
