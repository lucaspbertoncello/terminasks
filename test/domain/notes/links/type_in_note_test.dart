import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/notes/lines/note_edit.dart';
import 'package:terminasks/domain/notes/links/fold_links.dart';
import 'package:terminasks/domain/notes/links/link_marks.dart';
import 'package:terminasks/domain/notes/links/type_in_note.dart';

import '../../../support/notes/shown_arrows.dart';

/// [inserted] typed at the end of [text], or over its last [over] letters.
NoteEdit? _typeAtEnd(
  String text,
  String inserted, {
  int over = 0,
  LinkMarks? marks,
}) => typeInNote(
  text,
  start: text.length - over,
  end: text.length,
  inserted: inserted,
  marks: marks ?? LinkMarks(text),
);

void main() {
  test('what is typed takes the place of the selection', () {
    final edit = typeInNote(
      'ver a planta hoje',
      start: 6,
      end: 12,
      inserted: 'casa',
      marks: LinkMarks(''),
    );

    expect(edit, (text: 'ver a casa hoje', caret: 10));
  });

  test('of what is typed, what fits goes in', () {
    final text = 'x' * 19990;

    expect(_typeAtEnd(text, 'y' * 20), (text: text + 'y' * 10, caret: 20000));
  });

  test('what is after the caret counts in what fits', () {
    final edit = typeInNote(
      'x' * 19999,
      start: 10,
      end: 10,
      inserted: 'ab',
      marks: LinkMarks(''),
    );

    expect(edit, (text: '${'x' * 10}a${'x' * 19989}', caret: 11));
  });

  test('the addresses put away count in what fits', () {
    final marks = LinkMarks('');
    final text = foldLinks('${'x' * 19960}[a](https://a.example.com)', marks);

    expect(_typeAtEnd(text, 'y' * 20, marks: marks)?.text, text + 'y' * 14);
  });

  test('an emoji does not go in by half', () {
    expect(_typeAtEnd('x' * 19999, '😀'), isNull);
    expect(_typeAtEnd('x' * 19998, '😀')?.text, '${'x' * 19998}😀');
  });

  test('in a full note, a letter stays when what is typed over it does not '
      'fit', () {
    expect(_typeAtEnd('x' * 20000, '😀', over: 1), isNull);
    expect(_typeAtEnd('x' * 20000, 'y', over: 1)?.caret, 20000);
  });

  test('a note past the limit only gets shorter, and is never cut', () {
    final text = 'x' * 20010;

    expect(_typeAtEnd(text, 'y'), isNull);
    expect(_typeAtEnd(text, '', over: 1), (text: 'x' * 20009, caret: 20009));
  });

  test('a space puts away the address before it', () {
    final marks = LinkMarks('');
    final edit = _typeAtEnd('https://a.example.com', ' ', marks: marks);

    expect(shownArrows(edit?.text ?? '', marks), '[a.example.com]↗ ');
    expect(edit?.caret, 17);
  });

  test('an address that does not fit put away stays written', () {
    const address = 'https://a.example.com';
    final body = '${'x' * (19995 - address.length - 1)} $address';
    final marks = LinkMarks(body);

    expect(foldLinks(body, marks), body);
    expect(_typeAtEnd(body, ' ', marks: marks)?.text, '$body ');
  });

  test('erasing puts no link away', () {
    const text = 'https://a.example.com ab';

    expect(_typeAtEnd(text, '', over: 1)?.text, 'https://a.example.com a');
  });

  test('the line breaks of Windows are one each', () {
    expect(_typeAtEnd('', 'a\r\nb\rc\n'), (text: 'a\nb\nc\n', caret: 6));
  });

  test('a mark that comes from outside makes no link', () {
    final marks = LinkMarks('');
    final text = foldLinks('[a](https://a.example.com) ', marks);
    final mark = marks.markOf('https://a.example.com') ?? '';

    expect(_typeAtEnd(text, '[b]$mark', marks: marks)?.text, '$text[b]');
    expect(_typeAtEnd(text, mark, over: 1, marks: marks), isNull);
  });
}
