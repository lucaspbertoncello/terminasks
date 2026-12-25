import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/notes/lines/toggle_box.dart';

import '../../../support/oracle/oracle_file.dart';
import '../../../support/oracle/oracle_notes.dart';

void main() {
  test('Ctrl+Enter turns the line of the caret as today', () {
    final entries = oracleEntries(oracleNoteRules('toggles'));
    expect(entries, hasLength(15));
    for (final entry in entries) {
      final text = entry['text'] as String;
      final caret = entry['caret'] as int;

      expect(
        toggleAtCaret(text, caret),
        oracleNoteEdit(entry['result']),
        reason: '$text at $caret',
      );
    }
  });

  test('a box of the reading is turned as today', () {
    final entries = oracleEntries(oracleNoteRules('lineToggles'));
    expect(entries, hasLength(8));
    for (final entry in entries) {
      final line = entry['line'] as int;

      expect(
        toggleBox(entry['text'] as String, line),
        entry['result'],
        reason: 'line $line',
      );
    }
  });

  for (final (name, caret, expected) in const [
    ('at its end, the caret is of the line', 5, '[x] a\n[ ] b'),
    ('after the break, the caret is of the next one', 6, '[ ] a\n[x] b'),
  ]) {
    test(name, () {
      expect(toggleAtCaret('[ ] a\n[ ] b', caret)?.text, expected);
    });
  }

  test('a new box in the middle leaves the other lines as they are', () {
    final edit = toggleAtCaret(' - a \n\t- b\n- c ', 10);

    expect(edit, (text: ' - a \n\t[ ] b\n- c ', caret: 12));
  });

  test('a box of the reading leaves the other lines as they are', () {
    final text = toggleBox(' [ ] a \n\t[X] b\n[ ] c ', 1);

    expect(text, ' [ ] a \n\t[ ] b\n[ ] c ');
  });

  test('on the empty first line there is nothing to turn', () {
    expect(toggleAtCaret('\n[ ] a', 0), isNull);
  });

  test('only a box at the start of the line is turned', () {
    expect(toggleAtCaret('ver [x] depois', 0), isNull);
    expect(toggleAtCaret('ver [ ] depois', 0), isNull);
  });

  test('only a dash at the start of the line becomes a box', () {
    expect(toggleAtCaret('casa - rua', 10), isNull);
  });

  test('a dash alone is not yet an item to turn', () {
    expect(toggleAtCaret('-', 1), isNull);
    expect(toggleAtCaret('  -', 3), isNull);
  });

  test('an item with a tab after the dash becomes a box', () {
    expect(toggleAtCaret('-\ta', 3), (text: '[ ] a', caret: 5));
  });

  test('the number one past the last line is of no line', () {
    expect(toggleBox('[ ] a', 1), isNull);
  });
}
