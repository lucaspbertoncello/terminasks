import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/notes/links/fold_links.dart';
import 'package:terminasks/domain/notes/links/link_marks.dart';
import 'package:terminasks/domain/notes/links/paste_in_note.dart';

import '../../../support/notes/all_marks.dart';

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
  test('a known mark is taken out of a text that comes from outside', () {
    final marks = LinkMarks('');
    final text = foldLinks('[a](https://b.example.com) ', marks);
    final mark = marks.markOf('https://b.example.com');

    expect(_pasteAtEnd(text, 'b$mark', marks: marks)?.text, '${text}b');
  });

  test('an unknown mark stays in the text, and is never given', () {
    final marks = LinkMarks('');
    final paste = _pasteAtEnd('', 'a\uE000 $_address', marks: marks);

    expect(paste?.text, 'a\uE000 [a.example.com]\uE001');
  });

  test('with no mark left, an address is written in full', () {
    final marks = LinkMarks(allMarks);

    expect(
      _pasteAtEnd('planta', _address, over: 6, marks: marks)?.text,
      '[planta]($_address)',
    );
    expect(
      _pasteAtEnd('[planta]', _address, marks: marks)?.text,
      '[planta]($_address)',
    );
    expect(_pasteAtEnd('ver ', _address, marks: marks)?.text, 'ver $_address');
  });

  test('with no mark left, the address of a link is changed in full', () {
    final marks = LinkMarks(allMarks.substring(1));
    final text = foldLinks('[a](https://b.example.com)', marks);
    final paste = pasteInNote(
      text,
      start: 1,
      end: 2,
      pasted: _address,
      marks: marks,
    );

    expect(text, '[a]\uE000');
    expect(paste?.text, '[a]($_address)');
    expect((paste?.start, paste?.end), (1, 2));
  });
}
