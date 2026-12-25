import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/shared/text_field/text_length_limit.dart';

void main() {
  test('a text that fits is not touched', () {
    final value = _at('abc|de')
        .copyWith(composing: const TextRange(start: 0, end: 3));

    expect(_limited(5, _at('ab|de'), value), value);
  });

  for (final (name, max, before, after, expected) in const [
    ('what is typed at the end stops', 5, 'abcde|', 'abcdeX|', 'abcde|'),
    ('what is typed in the middle stops', 5, 'ab|cde', 'abX|cde', 'ab|cde'),
    ('of what is pasted, the beginning', 5, 'abc|', 'abcXYZW|', 'abcXY|'),
    ('pasted at the start', 5, '|abc', 'XYZW|abc', 'XY|abc'),
    (
      'pasted the same letters as what is there', 5, '|aaa', 'aaaa|aaa', //
      'aa|aaa',
    ),
    ('pasted over what was selected', 5, 'a[bcd]e', 'aVWXYZ|e', 'aVWX|e'),
    ('an emoji that does not fit whole', 4, 'abc|', 'abc😀|', 'abc|'),
    ('an emoji after one that fits', 5, 'abc|', 'abc😀😀|', 'abc😀|'),
    ('nothing after an emoji that does not fit', 3, '|', 'XY😀Z|', 'XY|'),
    ('a family is one letter', 7, 'ab|', 'ab👨‍👩‍👧|', 'ab|'),
    ('an emoji over another with the same half', 3, '[😀]', '😁😁|', '😁|'),
    ('an emoji over another when nothing more fits', 2, 'a[😀]', 'a😁|', 'a|'),
    ('a text already too long gets shorter', 3, 'abcde|', 'abcd|', 'abcd|'),
    ('and not longer', 3, 'ab|cde', 'abX|cde', 'ab|cde'),
  ]) {
    test('$name: $before to $after', () {
      expect(_limited(max, _at(before), _at(after)), _at(expected));
    });
  }

  test(
    'with 85 letters of 90 and the cursor at the start, 5 of 10 come in',
    () {
      final there = 'a' * 85;

      final value = _limited(90, _at('|$there'), _at('0123456789|$there'));

      expect(value, _at('01234|$there'));
    },
  );
}

TextEditingValue _limited(
  int max,
  TextEditingValue before,
  TextEditingValue after,
) {
  return TextLengthLimit(max).formatEditUpdate(before, after);
}

/// The text of [drawing], with the cursor at `|` or the selection inside `[]`.
TextEditingValue _at(String drawing) {
  final start = drawing.indexOf(RegExp(r'[|\[]'));
  final end = drawing.contains(']') ? drawing.indexOf(']') - 1 : start;
  return TextEditingValue(
    text: drawing.replaceAll(RegExp(r'[|\[\]]'), ''),
    selection: TextSelection(baseOffset: start, extentOffset: end),
  );
}
