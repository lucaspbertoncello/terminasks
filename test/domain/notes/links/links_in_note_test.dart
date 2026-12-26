import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/notes/lines/note_part.dart';
import 'package:terminasks/domain/notes/lines/reading_lines.dart';
import 'package:terminasks/domain/notes/links/fold_links.dart';
import 'package:terminasks/domain/notes/links/link_marks.dart';
import 'package:terminasks/domain/notes/links/links_in_note.dart';

import '../../../support/notes/shown_arrows.dart';
import '../../../support/oracle/oracle_file.dart';
import '../../../support/oracle/oracle_notes.dart';

const String _a = 'https://a.example.com';
const String _b = 'https://b.example.com';

/// The addresses of the links that are read in [body], in order.
List<String?> _readIn(String body) => [
  for (final line in readingLines(body))
    for (final part in line.parts)
      if (part.kind == NotePartKind.link) part.address,
];

List<String> _addresses(List<LinkInNote> links) => [
  for (final link in links) link.address,
];

/// The word of each link of [text] and what is on its second stretch, with an
/// arrow for a mark.
List<(String, String)> _stretches(String text, LinkMarks marks) => [
  for (final link in linksInNote(text, marks))
    (
      text.substring(link.wordStart, link.wordEnd),
      shownArrows(text.substring(link.start, link.end), marks),
    ),
];

void main() {
  test('the links of the field are the ones that are read, in the same '
      'order', () {
    final entries = oracleEntries(oracleNoteRules('writing'));
    expect(entries, hasLength(20));
    for (final entry in entries) {
      final body = entry['body'] as String;
      final marks = LinkMarks(body);
      final text = foldLinks(body, marks);
      final links = linksInNote(text, marks);

      expect(_addresses(links), entry['addresses'], reason: body);
      expect(_addresses(links), _readIn(body), reason: body);
      for (final link in links) {
        expect(text.substring(link.wordEnd, link.start), ']', reason: body);
        expect(
          marks.addressOf(text.substring(link.start, link.end)),
          link.address,
          reason: body,
        );
      }
    }
  });

  test('a link written in full has the same number and the same address as '
      'one put away', () {
    for (final entry in oracleEntries(oracleNoteRules('writing'))) {
      final body = entry['body'] as String;

      expect(
        _addresses(linksInNote(body, LinkMarks(body))),
        entry['addresses'],
        reason: body,
      );
    }
  });

  test('each link says where its word and its address are', () {
    final marks = LinkMarks('');
    final text = '${foldLinks('é [casa]($_a)', marks)} e [rua]($_b)\n$_a.';

    expect(_stretches(text, marks), [
      ('casa', '↗'),
      ('rua', _b),
      ('$_a.', '$_a.'),
    ]);
  });

  test('a mark away from its word is a link with no word', () {
    final marks = LinkMarks('');
    final text = 'casa]${marks.markOf(_a)}';

    expect(_stretches(text, marks), [('', '↗')]);
    expect(linksInNote(text, marks).single.wordStart, 5);
  });

  test('what opens nothing is not a link', () {
    final marks = LinkMarks('\uE000');

    expect(
      _stretches(
        '[clique](javascript:alert) \uE000 [a]\uE000 [b] [casa]($_a)',
        marks,
      ),
      [('casa', _a)],
    );
  });

  for (final shown in ['[a↗ e b]↗', 'casa]↗', '[a]↗↗']) {
    test('$shown, once put away, is read with the links it is written '
        'with', () {
      final marks = LinkMarks('');
      final addresses = [_a, _b].iterator;
      final text = shown.replaceAllMapped('↗', (_) {
        addresses.moveNext();
        return marks.markOf(addresses.current) ?? '';
      });
      final body = unfoldLinks(text, marks);
      final folded = foldLinks(body, marks);

      expect(_readIn(body), isNotEmpty);
      expect(_addresses(linksInNote(folded, marks)), _readIn(body));
      expect(
        _addresses(linksInNote(folded, marks)),
        addressesIn(folded, marks),
      );
    });
  }
}
