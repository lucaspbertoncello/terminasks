import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/notes/lines/continue_list.dart';

import '../../../support/oracle/oracle_file.dart';
import '../../../support/oracle/oracle_notes.dart';

void main() {
  test('Enter continues and ends a list as today', () {
    final entries = oracleEntries(oracleNoteRules('enters'));
    expect(entries, hasLength(17));
    for (final entry in entries) {
      final text = entry['text'] as String;
      final caret = entry['caret'] as int;

      expect(
        continueList(text, caret),
        oracleNoteEdit(entry['result']),
        reason: '$text at $caret',
      );
    }
  });

  test('ending a list in the middle leaves the other lines as they are', () {
    expect(continueList('a\n- \nb', 4), (text: 'a\n\nb', caret: 2));
  });

  test('a new item in the middle leaves the other lines as they are', () {
    final edit = continueList(' a \n\t- um\n b ', 9);

    expect(edit, (text: ' a \n\t- um\n\t- \n b ', caret: 13));
  });

  test('on the empty first line there is nothing to continue', () {
    expect(continueList('\n- a', 0), isNull);
  });

  test('a character that only trim takes is something in an item', () {
    expect(continueList('- \u0085', 3), (text: '- \u0085\n- ', caret: 6));
  });

  test('an item with only a tab after the space is empty', () {
    expect(continueList('- \t', 3), (text: '', caret: 0));
  });
}
