import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/notes/lines/note_part.dart';
import 'package:terminasks/domain/notes/lines/writing_lines.dart';
import 'package:terminasks/domain/notes/links/fold_links.dart';
import 'package:terminasks/domain/notes/links/link_marks.dart';

import '../../../support/notes/note_lines_json.dart';
import '../../../support/oracle/oracle_file.dart';
import '../../../support/oracle/oracle_notes.dart';

/// The parts of [line], the only one of a note.
List<NotePart> _partsOf(String line, [LinkMarks? marks]) =>
    writingLines(line, marks ?? LinkMarks(line)).single.parts;

void main() {
  final entries = oracleEntries(oracleNoteRules('writing'));

  test('a note is written as today', () {
    expect(entries, hasLength(20));
    for (final entry in entries) {
      final body = entry['body'] as String;
      final marks = LinkMarks(body);
      final lines = writingLines(foldLinks(body, marks), marks);

      expect(
        noteLinesJson(lines),
        todayNoteLines(entry['lines']),
        reason: body,
      );
    }
  });

  test('the parts of a line are the line, letter by letter', () {
    for (final entry in entries) {
      final body = entry['body'] as String;
      final marks = LinkMarks(body);
      for (final text in [body, foldLinks(body, marks)]) {
        final lines = writingLines(
          text,
          marks,
        ).map((line) => line.parts.map((part) => part.text).join());

        expect(lines.join('\n'), text);
      }
    }
  });

  test('a link written in full has its word and its address apart', () {
    expect(_partsOf('ver [a](https://a.example.com) x'), const [
      NotePart('ver ', NotePartKind.plain),
      NotePart('[', NotePartKind.bracket),
      NotePart('a', NotePartKind.link),
      NotePart('](https://a.example.com)', NotePartKind.bracket),
      NotePart(' x', NotePartKind.plain),
    ]);
  });

  test('an address written alone is a link', () {
    expect(_partsOf('ver https://a.example.com'), const [
      NotePart('ver ', NotePartKind.plain),
      NotePart('https://a.example.com', NotePartKind.link),
    ]);
  });

  test('an address that the app does not open is a text', () {
    expect(_partsOf('[a](javascript:x)'), const [
      NotePart('[a](javascript:x)', NotePartKind.plain),
    ]);
  });

  test('a mark away from its word is an arrow that opens', () {
    const address = 'https://a.example.com';
    final marks = LinkMarks('');
    final mark = marks.markOf(address) ?? '';

    expect(_partsOf('casa$mark', marks), [
      const NotePart('casa', NotePartKind.plain),
      NotePart(mark, NotePartKind.arrow, address: address),
    ]);
    expect(_partsOf('[]$mark', marks), [
      const NotePart('[', NotePartKind.bracket),
      const NotePart(']', NotePartKind.bracket),
      NotePart(mark, NotePartKind.arrow, address: address),
    ]);
  });

  test('a character that stands for no address is a text', () {
    expect(_partsOf('ver [a]\uE000 e \uE001'), const [
      NotePart('ver [a]\uE000 e \uE001', NotePartKind.plain),
    ]);
  });
}
