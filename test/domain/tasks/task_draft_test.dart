import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/notes/new_note.dart';

import '../../support/tasks/sample_draft.dart';

void main() {
  test('onDay changes the day and nothing else', () {
    final draft = sampleDraft(note: (id: 'n1', isNew: true));

    final moved = draft.onDay(Day(2026, 12, 28));

    expect(moved.day, Day(2026, 12, 28));
    expect(moved.title, draft.title);
    expect(moved.description, draft.description);
    expect(moved.times, draft.times);
    expect(moved.priority, draft.priority);
    expect(moved.categoryId, draft.categoryId);
    expect(moved.note, (id: 'n1', isNew: true));
  });

  test('asks for a new note with its title and its description', () {
    final draft = sampleDraft(
      title: ' Regar tudo ',
      note: (id: 'n1', isNew: true),
    );

    expect(
      draft.newNote,
      NewNote(
        id: 'n1',
        title: 'Regar tudo',
        body: '\$ Regar tudo\nCom o regador novo.\n',
      ),
    );
  });

  test('asks for no new note with one that exists, or with none', () {
    expect(sampleDraft(note: (id: 'n1', isNew: false)).newNote, isNull);
    expect(sampleDraft().newNote, isNull);
  });
}
