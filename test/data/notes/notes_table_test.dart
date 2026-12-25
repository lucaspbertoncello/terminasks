import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/database/app_database.dart';

import '../../support/database/sample_rows.dart';
import '../../support/database/table_rules.dart';

void main() {
  late AppDatabase database;

  setUp(() async {
    database = AppDatabase(NativeDatabase.memory());
    await insertRow(database, 'note_folders', noteFolderRow);
  });
  tearDown(() => database.close());

  Future<void> insert([SampleRow changes = const {}]) {
    return insertRow(database, 'notes', {...noteRow, ...changes});
  }

  test('takes a note', () async {
    await insert();

    final row = await database.select(database.notesTable).getSingle();
    expect(
      row,
      NoteRow(
        id: 'note-1',
        folderId: 'folder-1',
        title: 'bread',
        body: 'flour and water',
        createdAt: savedMoment,
        updatedAt: savedMoment,
      ),
    );
  });

  testInstantColumns(insert, ['created_at', 'updated_at']);
  testEmptyColumns(
    insert,
    table: 'notes',
    row: noteRow,
    optional: {'folder_id'},
  );

  test('takes a title of 1 letter and one of 60', () async {
    await insert({'id': 'short', 'title': 'a'});
    await expectLater(insert({'id': 'long', 'title': 'a' * 60}), completes);
  });

  for (final length in [0, 61]) {
    test('refuses a title of $length letters', () async {
      await expectLater(
        insert({'title': 'a' * length}),
        refusedByCheck('length(title) BETWEEN 1 AND 60'),
      );
    });
  }

  test('takes a body that is empty or has 20000 letters', () async {
    await insert({'id': 'empty', 'body': ''});
    await expectLater(insert({'id': 'full', 'body': 'a' * 20000}), completes);
  });

  test('refuses a body of 20001 letters', () async {
    await expectLater(
      insert({'body': 'a' * 20001}),
      refusedByCheck('length(body) <= 20000'),
    );
  });

  test('refuses a folder that does not exist', () async {
    await expectLater(
      insert({'folder_id': 'missing'}),
      refusedWith(foreignKeyFailed),
    );
  });

  test('goes back to the root when its folder is deleted', () async {
    await insert();

    await database.customStatement('DELETE FROM note_folders');

    final rows = await rowsOf(database, 'notes');
    expect(rows.single['folder_id'], isNull);
  });

  test('refuses the same id twice', () async {
    await insert();

    await expectLater(
      insert(),
      refusedWith('UNIQUE constraint failed: notes.id'),
    );
  });
}
