import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/notes/lines/note_part.dart';

void main() {
  test('two parts with the same things are equal', () {
    // Not constants: two equal constants are the same object.
    NotePart part([
      String text = 'a',
      NotePartKind kind = NotePartKind.link,
      String? address,
    ]) => NotePart(text, kind, address: address);

    expect(part(), part());
    expect(part().hashCode, part().hashCode);
    expect(part(), isNot(part('b')));
    expect(part(), isNot(part('a', NotePartKind.plain)));
    expect(part(), isNot(part('a', NotePartKind.link, 'mailto:a@example.com')));
  });
}
