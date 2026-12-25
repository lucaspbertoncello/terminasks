import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/notes/links/fold_links.dart';
import 'package:terminasks/domain/notes/links/link_marks.dart';
import 'package:terminasks/domain/notes/links/note_length.dart';

void main() {
  test('a note has at most 20,000 letters', () {
    expect(maxNoteLength, 20000);
  });

  test('a note is as long as what is saved', () {
    const body = 'ver [a](https://a.example.com/x) e \uE000 ↗ 😀';
    final marks = LinkMarks(body);
    final text = foldLinks(body, marks);

    expect(text, hasLength(lessThan(body.length)));
    expect(storedLength(text, marks), body.length);
  });
}
