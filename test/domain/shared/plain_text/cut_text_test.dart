import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/shared/plain_text/cut_text.dart';

void main() {
  for (final (name, text, length, expected) in [
    ('a text that fits stays', 'abc', 3, 'abc'),
    ('a text shorter than the length stays', 'abc', 10, 'abc'),
    ('a longer text is cut', 'abcdef', 4, 'abcd'),
    ('half of an emoji is left out', '${'a' * 59}😀', 60, 'a' * 59),
    ('an emoji that fits stays whole', '${'a' * 58}😀', 60, '${'a' * 58}😀'),
    ('a cut after an emoji keeps it', '😀bc', 2, '😀'),
    ('nothing of an emoji in one unit', '😀', 1, ''),
    ('nothing when the length is zero', 'abc', 0, ''),
    ('nothing when the length is less than zero', 'abc', -1, ''),
  ]) {
    test(name, () => expect(cutText(text, length), expected));
  }
}
