import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'sample_rows.dart';

/// Inserts the sample row of a table with [changes] over it.
typedef Insert = Future<void> Function(SampleRow changes);

/// What SQLite says when a row points to one that does not exist, or when a
/// row that is pointed to cannot go.
const String foreignKeyFailed = 'FOREIGN KEY constraint failed';

/// The database refuses the statement, with exactly this [message].
Matcher refusedWith(String message) {
  return throwsA(
    isA<SqliteException>().having((error) => error.message, 'message', message),
  );
}

/// The database refuses the statement because of this [check].
Matcher refusedByCheck(String check) {
  return refusedWith('CHECK constraint failed: $check');
}

/// One test for each of [columns], which takes only a day.
void testDayColumns(Insert insert, List<String> columns) {
  for (final column in columns) {
    test('refuses a $column out of the day format', () async {
      await expectLater(
        insert({column: '2026-1-01'}),
        refusedByCheck(
          "$column GLOB '[0-9][0-9][0-9][0-9]-[01][0-9]-[0-3][0-9]'",
        ),
      );
    });
  }
}

/// One test for each of [columns], which takes only a time of the day.
void testTimeColumns(Insert insert, List<String> columns) {
  for (final column in columns) {
    test('refuses a $column out of the time format', () async {
      await expectLater(
        insert({column: '24:00'}),
        refusedByCheck(
          "$column GLOB '[0-2][0-9]:[0-5][0-9]' AND $column < '24:00'",
        ),
      );
    });
  }
}

/// One test for each of [columns], which takes only an instant in UTC.
void testInstantColumns(Insert insert, List<String> columns) {
  for (final column in columns) {
    test('refuses a $column without the Z', () async {
      await expectLater(
        insert({column: '2026-12-24T17:36:00.000'}),
        refusedByCheck("$column GLOB '????-??-??T??:??:??.???Z'"),
      );
    });
  }
}

/// One test for each column of [row]: only the [optional] ones of [table] may
/// be left with no value.
void testEmptyColumns(
  Insert insert, {
  required String table,
  required SampleRow row,
  Set<String> optional = const {},
}) {
  for (final column in row.keys) {
    if (optional.contains(column)) {
      test('takes a row with no $column', () async {
        await expectLater(insert({column: null}), completes);
      });
    } else {
      test('requires $column', () async {
        await expectLater(
          insert({column: null}),
          refusedWith('NOT NULL constraint failed: $table.$column'),
        );
      });
    }
  }
}

/// The rules of what a task asks for, which a task and a part of a routine
/// share: title, description and priority.
void testContentRules(Insert insert) {
  _testTitle(insert);
  _testDescription(insert);
  _testPriority(insert);
}

void _testTitle(Insert insert) {
  const check = 'length(title) BETWEEN 1 AND 90 AND title = trim(title)';
  final titles = {
    'empty': '',
    'of 91 letters': 'a' * 91,
    'starting with a space': ' seeds',
    'ending with a space': 'seeds ',
  };
  for (final MapEntry(key: name, value: title) in titles.entries) {
    test('refuses a title $name', () async {
      await expectLater(insert({'title': title}), refusedByCheck(check));
    });
  }

  test('takes a title of 1 letter and one of 90', () async {
    await insert({'id': 'short', 'title': 'a'});
    await expectLater(insert({'id': 'long', 'title': 'a' * 90}), completes);
  });
}

void _testDescription(Insert insert) {
  test('takes a description that is empty or has 280 letters', () async {
    await insert({'id': 'empty', 'description': ''});
    await expectLater(
      insert({'id': 'full', 'description': 'a' * 280}),
      completes,
    );
  });

  test('refuses a description of 281 letters', () async {
    await expectLater(
      insert({'description': 'a' * 281}),
      refusedByCheck('length(description) <= 280'),
    );
  });
}

void _testPriority(Insert insert) {
  test('takes the priorities 1 and 4', () async {
    await insert({'id': 'low', 'priority': 1});
    await expectLater(insert({'id': 'high', 'priority': 4}), completes);
  });

  for (final priority in [0, 5]) {
    test('refuses the priority $priority', () async {
      await expectLater(
        insert({'priority': priority}),
        refusedByCheck('priority BETWEEN 1 AND 4'),
      );
    });
  }
}
