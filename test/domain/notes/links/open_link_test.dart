import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/notes/links/fold_links.dart';
import 'package:terminasks/domain/notes/links/link_marks.dart';
import 'package:terminasks/domain/notes/links/links_in_note.dart';
import 'package:terminasks/domain/notes/links/open_link.dart';

const String _a = 'https://a.example.com';
const String _b = 'https://b.example.com/x';

/// Opens the link number [index] of [text], and gives the new text and what is
/// selected in it.
(String, String) _open(String text, int index, LinkMarks marks) {
  final link = linksInNote(text, marks)[index];
  final opened = openLink(text, link, marks);
  return (opened.text, opened.text.substring(opened.start, opened.end));
}

void main() {
  test('the address of a link comes back between parentheses, selected', () {
    final marks = LinkMarks('');
    final text = foldLinks('ver [casa]($_a) e [rua]($_b).', marks);
    final [first, second] = linksInNote(text, marks);

    expect(_open(text, 0, marks), (
      'ver [casa]($_a) e [rua]${marks.markOf(second.address)}.',
      _a,
    ));
    expect(_open(text, 1, marks), (
      'ver [casa]${marks.markOf(first.address)} e [rua]($_b).',
      _b,
    ));
  });

  test('an address that is already written is only selected', () {
    final marks = LinkMarks('');
    const text = 'ver $_a e [rua]($_b)';

    expect(_open(text, 0, marks), (text, _a));
    expect(_open(text, 1, marks), (text, _b));
  });

  test('a mark with no word becomes the address between parentheses', () {
    final marks = LinkMarks('');

    expect(_open('casa]${marks.markOf(_a)}', 0, marks), ('casa]($_a)', _a));
  });
}
