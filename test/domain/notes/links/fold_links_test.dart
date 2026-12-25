import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/notes/links/fold_links.dart';
import 'package:terminasks/domain/notes/links/link_marks.dart';
import 'package:terminasks/domain/notes/links/note_length.dart';

import '../../../support/notes/all_marks.dart';
import '../../../support/notes/shown_arrows.dart';
import '../../../support/oracle/oracle_file.dart';
import '../../../support/oracle/oracle_notes.dart';

void main() {
  test('the addresses are put away and written back as today', () {
    final entries = oracleEntries(oracleNoteRules('writing'));
    expect(entries, hasLength(20));
    for (final entry in entries) {
      final body = entry['body'] as String;
      final marks = LinkMarks(body);
      final text = foldLinks(body, marks);

      expect(shownArrows(text, marks), entry['shown'], reason: body);
      expect(addressesIn(text, marks), entry['addresses'], reason: body);
      expect(unfoldLinks(text, marks), entry['back'], reason: body);
    }
  });

  test('what is written back is put away again with no change', () {
    for (final entry in oracleEntries(oracleNoteRules('reading'))) {
      final body = entry['body'] as String;
      final marks = LinkMarks(body);
      final saved = unfoldLinks(foldLinks(body, marks), marks);

      expect(unfoldLinks(foldLinks(saved, marks), marks), saved, reason: body);
    }
  });

  test('a ¤ in the word and in the address is a common character', () {
    final marks = LinkMarks('');
    final text = foldLinks('[a¤](https://a.example.com/¤)', marks);

    expect(shownArrows(text, marks), '[a¤]↗');
    expect(addressesIn(text, marks), ['https://a.example.com/¤']);
  });

  test('a character of a note is written back as itself', () {
    const body = '\uE000 [a](https://a.example.com) \uE001';
    final marks = LinkMarks(body);
    final text = foldLinks(body, marks);

    expect(text, '\uE000 [a]\uE002 \uE001');
    expect(unfoldLinks(text, marks), body);
  });

  test('with no mark left, the links stay written', () {
    final body = '$allMarks [a](https://a.example.com) https://b.example.com';

    expect(foldLinks(body, LinkMarks(body)), body);
  });

  test(
    'an address alone stays written when putting it away passes the limit',
    () {
      const address = 'https://a.example.com';
      // Put away, `[a.example.com](` and `)` make it 17 longer.
      final fits = '${'x' * (20000 - 17 - 22)} $address';
      final marks = LinkMarks('');

      expect(
        shownArrows(foldLinks(fits, marks), marks),
        endsWith(' [a.example.com]↗'),
      );
      expect(storedLength(foldLinks(fits, marks), marks), 20000);
      expect(foldLinks('x$fits', marks), 'x$fits');
    },
  );

  test('the links are put away in order while they fit', () {
    const body =
        'https://a.example.com https://b.example.com '
        '[c](https://c.example.com)';
    final marks = LinkMarks('');
    final text = foldLinks(body, marks, limit: body.length + 17);

    expect(
      shownArrows(text, marks),
      '[a.example.com]↗ https://b.example.com [c]↗',
    );
  });

  test('a link with a word is put away also in a note past the limit', () {
    final body = '${'x' * 20000}[a](https://a.example.com)';
    final marks = LinkMarks('');

    expect(shownArrows(foldLinks(body, marks), marks), endsWith('x[a]↗'));
  });
}
