import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/notes/links/fold_links.dart';
import 'package:terminasks/domain/notes/links/link_marks.dart';
import 'package:terminasks/domain/notes/links/paste_in_note.dart';

import '../../../support/notes/shown_arrows.dart';

const String _address = 'https://a.example.com/x';

/// [pasted] at the end of [text], or over its last [over] letters.
NotePaste? _pasteAtEnd(
  String text,
  String pasted, {
  int over = 0,
  LinkMarks? marks,
}) => pasteInNote(
  text,
  start: text.length - over,
  end: text.length,
  pasted: pasted,
  marks: marks ?? LinkMarks(text),
);

void main() {
  test('the line breaks of Windows are one each', () {
    final paste = _pasteAtEnd('', 'a\r\nb\rc');

    expect(paste?.text, 'a\nb\nc');
    expect(paste?.end, 5);
  });

  test('nothing pasted leaves the selection', () {
    expect(_pasteAtEnd('casa', '', over: 4), isNull);
  });

  for (final (name, text) in const [
    ('an item', '- '),
    ('a word that is not closed', '[casa '),
    ('a word of another line', '[casa]\n'),
    ('a word with a character of private use', '[\uE005]'),
    ('a done box', '[X]'),
    ('an open box', '- a\n  [ ]'),
  ]) {
    test('after $name, an address is a link of its own', () {
      final marks = LinkMarks('');
      final paste = _pasteAtEnd(text, _address, marks: marks);

      expect(shownArrows(paste?.text ?? '', marks), '$text[a.example.com]↗');
    });
  }

  test('after a word in brackets in a box, an address is of the word', () {
    final marks = LinkMarks('');
    final paste = _pasteAtEnd('[x] [casa]', _address, marks: marks);

    expect(shownArrows(paste?.text ?? '', marks), '[x] [casa]↗');
  });

  for (final (name, text, start, end, after) in const [
    (
      'a word that ends in another line',
      '[a\n]',
      2,
      2,
      '[a[a.example.com]↗\n]',
    ),
    ('a [ before the ]', '[a  [b]', 3, 3, '[a [a.example.com]↗ [b]'),
    ('a selection after a word', '[a][b]', 3, 6, '[a][a.example.com]↗'),
    ('a ] in the selection', 'a]', 0, 2, '[a.example.com]↗'),
    ('the word of no link', '[a]', 1, 2, '[$_address]'),
    ('the beginning of a word', '[ab]', 1, 2, '[${_address}b]'),
    ('a ( and spaces', '[a](\n ', 6, 6, '[a](\n $_address'),
  ]) {
    test('with $name, an address is of no word', () {
      final marks = LinkMarks(text);
      final paste = pasteInNote(
        text,
        start: start,
        end: end,
        pasted: _address,
        marks: marks,
      );

      expect(shownArrows(paste?.text ?? '', marks), after);
    });
  }

  test('over the beginning of the word of a link, an address is a text', () {
    final marks = LinkMarks('');
    final text = foldLinks('[ab](https://b.example.com)', marks);
    final paste = pasteInNote(
      text,
      start: 1,
      end: 2,
      pasted: _address,
      marks: marks,
    );

    expect(shownArrows(paste?.text ?? '', marks), '[${_address}b]↗');
    expect(paste?.isLinkChanged, isFalse);
  });

  test('a character that only trim takes makes an address a text', () {
    final marks = LinkMarks('');
    final paste = _pasteAtEnd('a', '\u0085$_address', over: 1, marks: marks);

    expect(shownArrows(paste?.text ?? '', marks), '\u0085[a.example.com]↗');
  });

  test('two lines selected are not the word of a link', () {
    final marks = LinkMarks('');
    final paste = _pasteAtEnd('a\nb', _address, over: 3, marks: marks);

    expect(shownArrows(paste?.text ?? '', marks), '[a.example.com]↗');
  });

  test('an arrow selected is not in the word of a link', () {
    final marks = LinkMarks('');
    final text = 'a${marks.markOf('https://b.example.com')}';
    final paste = _pasteAtEnd(text, _address, over: 2, marks: marks);

    expect(shownArrows(paste?.text ?? '', marks), '[a.example.com]↗');
  });

  test('a text pasted puts away an address that the caret had left', () {
    final marks = LinkMarks('');
    final paste = _pasteAtEnd('https://b.example.com', ' casa', marks: marks);

    expect(shownArrows(paste?.text ?? '', marks), '[b.example.com]↗ casa');
    expect(paste?.end, 21);
  });

  test('a link pasted leaves written an address that the caret had left', () {
    final marks = LinkMarks('');
    final paste = _pasteAtEnd(
      'https://b.example.com',
      ' [a]($_address)',
      marks: marks,
    );

    expect(shownArrows(paste?.text ?? '', marks), 'https://b.example.com [a]↗');
  });

  test('the address of a link is changed, and its word stays selected', () {
    final marks = LinkMarks('');
    final text = foldLinks('ver [a](https://b.example.com) ok', marks);
    final paste = pasteInNote(
      text,
      start: 5,
      end: 6,
      pasted: _address,
      marks: marks,
    );

    expect(unfoldLinks(paste?.text ?? '', marks), 'ver [a]($_address) ok');
    expect((paste?.start, paste?.end), (5, 6));
    expect(paste?.isLinkChanged, isTrue);
  });

  test('only another address of a link says that a link was changed', () {
    expect(_pasteAtEnd('casa', _address, over: 4)?.isLinkChanged, isFalse);
    expect(_pasteAtEnd('casa', ' azul')?.isLinkChanged, isFalse);
  });
}
