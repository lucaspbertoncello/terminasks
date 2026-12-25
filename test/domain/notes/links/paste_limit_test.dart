import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/notes/links/fold_links.dart';
import 'package:terminasks/domain/notes/links/link_marks.dart';
import 'package:terminasks/domain/notes/links/note_length.dart';
import 'package:terminasks/domain/notes/links/paste_in_note.dart';

import '../../../support/notes/shown_arrows.dart';

/// 23 letters, and 40 when it is put away.
const String _address = 'https://a.example.com/x';

/// A note that ends in [end] and has room for [room] letters.
String _noteWith({required int room, String end = ''}) =>
    'x' * (20000 - room - end.length) + end;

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
  marks: marks ?? LinkMarks(''),
);

void main() {
  for (final room in const [0, 10, 20, 22]) {
    test('with room for $room, an address does not go in', () {
      expect(_pasteAtEnd(_noteWith(room: room), _address), isNull);
    });
  }

  for (final room in const [23, 30, 39]) {
    test('with room for $room, an address stays written', () {
      final text = _noteWith(room: room);
      final paste = _pasteAtEnd(text, _address);

      expect(paste?.text, '$text$_address');
      expect((paste?.start, paste?.end), (text.length + 23, text.length + 23));
    });
  }

  test('with room for 40, an address is put away', () {
    final marks = LinkMarks('');
    final text = _noteWith(room: 40);
    final after = _pasteAtEnd(text, _address, marks: marks)?.text ?? '';

    expect(shownArrows(after, marks), '$text[a.example.com]↗');
    expect(storedLength(after, marks), 20000);
  });

  test('over a word, an address goes in whole or nothing changes', () {
    final marks = LinkMarks('');
    // `[`, `](`, `)` and the address are 27 more than the word.
    final fits = _noteWith(room: 27, end: ' planta');

    expect(
      _pasteAtEnd(_noteWith(room: 0, end: ' planta'), _address, over: 6),
      isNull,
    );
    expect(_pasteAtEnd('x$fits', _address, over: 6), isNull);
    expect(
      shownArrows(
        _pasteAtEnd(fits, _address, over: 6, marks: marks)?.text ?? '',
        marks,
      ),
      endsWith('x [planta]↗'),
    );
  });

  test('after a word in brackets, it goes in whole or nothing changes', () {
    final fits = _noteWith(room: 25, end: '[a]');

    expect(_pasteAtEnd('x$fits', _address), isNull);
    expect(_pasteAtEnd(fits, _address)?.text, startsWith(fits));
  });

  test('after a ( opened by hand, it goes in whole or nothing changes', () {
    expect(_pasteAtEnd(_noteWith(room: 20, end: '[a]('), _address), isNull);
    expect(
      _pasteAtEnd(_noteWith(room: 23, end: '[a]('), _address)?.text,
      endsWith('[a]($_address'),
    );
  });

  for (final address in const [
    'mailto:ana@example.com',
    'HTTPS://a.example.com/x',
    'https://a.example.com/x_(y)',
  ]) {
    test('$address goes in whole or nothing changes', () {
      final marks = LinkMarks('');
      final room = address.length;
      final short = _noteWith(room: room - 1, end: '[a](');
      final fits = _noteWith(room: room, end: '[a](');
      final paste = _pasteAtEnd(fits, address, marks: marks);

      expect(_pasteAtEnd(short, address), isNull);
      expect(unfoldLinks(paste?.text ?? '', marks), '$fits$address');
    });
  }

  test('a longer address that does not fit does not take the place of '
      'another', () {
    final marks = LinkMarks('');
    final text = foldLinks(
      _noteWith(room: 1, end: '[a](https://b.example.com)'),
      marks,
    );
    NotePaste? change(String address) => pasteInNote(
      text,
      start: text.length - 3,
      end: text.length - 2,
      pasted: address,
      marks: marks,
    );

    expect(change('https://b.example.com/x'), isNull);
    expect(change('https://b.example.com/')?.isLinkChanged, isTrue);
  });

  test('in a note past the limit, a shorter address takes the place of '
      'another', () {
    final marks = LinkMarks('');
    final text = foldLinks('${'x' * 20000}[a](https://b.example.com/x)', marks);
    final paste = pasteInNote(
      text,
      start: 20001,
      end: 20002,
      pasted: 'https://b.example.com',
      marks: marks,
    );

    expect(paste?.isLinkChanged, isTrue);
  });

  test('a link that does not fit whole stops the text before it', () {
    final text = _noteWith(room: 10);

    expect(_pasteAtEnd(text, 'ver [a planta]($_address)')?.text, '${text}ver ');
    expect(_pasteAtEnd(_noteWith(room: 20), '[nota [1]($_address)'), isNull);
  });

  test('a link that fits whole goes in, and the text after it is cut', () {
    final marks = LinkMarks('');
    final text = _noteWith(room: 30);
    final paste = _pasteAtEnd(text, '[a]($_address) casa', marks: marks);

    expect(shownArrows(paste?.text ?? '', marks), '$text[a]↗ c');
  });

  test('a link that takes all the room goes in, without the text after it', () {
    final marks = LinkMarks('');
    final text = _noteWith(room: 28);
    final paste = _pasteAtEnd(text, '[a]($_address) casa', marks: marks);

    expect(shownArrows(paste?.text ?? '', marks), '$text[a]↗');
  });

  test('an address that takes all the room stays written, without the text '
      'after it', () {
    final text = _noteWith(room: 23);

    expect(_pasteAtEnd(text, '$_address casa')?.text, '$text$_address');
  });

  test('what is not a link is cut anywhere', () {
    final text = _noteWith(room: 10);

    expect(_pasteAtEnd(text, '[a](javascript:x)')?.text, '$text[a](javasc');
  });

  test('of a text, what fits goes in, with no emoji in half', () {
    final text = _noteWith(room: 3);

    expect(_pasteAtEnd(text, 'ab😀')?.text, '${text}ab');
    expect(_pasteAtEnd(_noteWith(room: 1), '😀'), isNull);
  });

  test('the addresses are put away in order while they fit', () {
    final marks = LinkMarks('');
    // Both written, and room to put only one away.
    final text = _noteWith(room: 47 + 17);
    final paste = _pasteAtEnd(text, '$_address $_address', marks: marks);

    expect(
      shownArrows(paste?.text ?? '', marks),
      '$text[a.example.com]↗ $_address',
    );
  });
}
