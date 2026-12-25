import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/notes/lines/continue_list.dart';
import 'package:terminasks/domain/notes/lines/note_edit.dart';
import 'package:terminasks/domain/notes/lines/toggle_box.dart';
import 'package:terminasks/domain/notes/links/link_marks.dart';
import 'package:terminasks/domain/notes/links/settle_links.dart';

import '../../../support/notes/all_marks.dart';
import '../../../support/notes/shown_arrows.dart';
import '../../../support/oracle/oracle_file.dart';
import '../../../support/oracle/oracle_notes.dart';

/// What Enter does at the end of [text], settled.
NoteEdit? _enter(String text, LinkMarks marks) {
  final edit = continueList(text, text.length);
  return edit == null ? null : settleEdit(text, edit, marks);
}

/// What Ctrl+Enter does at the end of [text], settled.
NoteEdit? _ctrlEnter(String text, LinkMarks marks) {
  final edit = toggleAtCaret(text, text.length);
  return edit == null ? null : settleEdit(text, edit, marks);
}

void main() {
  test('the links that the caret has left are put away as today', () {
    final entries = oracleEntries(oracleNoteRules('settles'));
    expect(entries, hasLength(13));
    for (final entry in entries) {
      final marks = LinkMarks('');
      final written = entry['text'] as String;
      final kept = marks.markOf('https://z.example.com') ?? '';
      final (:text, :caret) = settleLinks(
        written.replaceAll('↗', kept),
        entry['caret'] as int,
        marks,
      );

      expect(shownArrows(text, marks), entry['result'], reason: written);
      expect(caret, entry['caretAfter'], reason: written);
      expect(
        addressesIn(text, marks).where((it) => it != 'https://z.example.com'),
        entry['addresses'],
        reason: written,
      );
    }
  });

  test('an address before an arrow that was typed is put away', () {
    final marks = LinkMarks('');
    final edit = settleLinks('https://a.example.com]↗ ', 24, marks);

    expect(shownArrows(edit.text, marks), '[a.example.com]↗]↗ ');
  });

  test('with no mark left, a link stays written', () {
    final text = '$allMarks[a](https://a.example.com) https://b.example.com ';

    expect(settleLinks(text, text.length, LinkMarks(text)), (
      text: text,
      caret: text.length,
    ));
  });

  test('an address alone stays written when it would pass the limit', () {
    final text = '${'x' * 19980} https://a.example.com ';

    expect(settleLinks(text, text.length, LinkMarks('')).text, text);
  });

  test('the addresses already put away count in the limit', () {
    final marks = LinkMarks('');
    final kept = marks.markOf('https://z.example.com/${'z' * 19950}');
    final text = '[a]$kept https://a.example.com ';

    expect(settleLinks(text, text.length, marks).text, text);
  });

  group('a key of the lists', () {
    test('Enter puts away the address that the item ends with', () {
      final marks = LinkMarks('');
      final edit = _enter('- https://a.example.com', marks);

      expect(shownArrows(edit?.text ?? '', marks), '- [a.example.com]↗\n- ');
      expect(edit?.caret, 21);
    });

    test('in a full note, it changes nothing when the text gets longer', () {
      final text = '${'x' * 19994}\n- abc';
      expect(text, hasLength(20000));

      expect(_enter(text, LinkMarks('')), isNull);
      expect(_ctrlEnter(text, LinkMarks('')), isNull);
    });

    test('it may fill the note', () {
      final text = '${'x' * 19991}\n- abc';

      expect(_enter(text, LinkMarks(''))?.text, '$text\n- ');
      expect(_ctrlEnter(text, LinkMarks(''))?.text, endsWith('\n[ ] abc'));
    });

    test('the addresses count', () {
      final marks = LinkMarks('');
      final mark = marks.markOf('https://a.example.com');
      // The mark is 23 when it is saved.
      final text = '${'x' * (20000 - 23 - 8)}[a]$mark\n- a';

      expect(_enter(text, marks), isNull);
    });

    test('in a full note, a list ends and a box turns', () {
      final text = '${'x' * 19996}\n[ ]';

      expect(_ctrlEnter(text, LinkMarks(''))?.text, endsWith('\n[x]'));
      expect(_enter('${'x' * 19997}\n- ', LinkMarks('')), (
        text: '${'x' * 19997}\n',
        caret: 19998,
      ));
    });
  });
}
