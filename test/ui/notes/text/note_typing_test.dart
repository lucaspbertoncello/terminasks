import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/notes/links/link_marks.dart';
import 'package:terminasks/ui/notes/text/note_typing.dart';

import '../../../support/notes/shown_arrows.dart';

/// What the field has: [marked], with a `|` where the caret is, or at each end
/// of the selection. The letters between `{` and `}` are being composed.
TextEditingValue _value(String marked) {
  final start = marked.indexOf('{');
  final plain = marked.replaceAll(RegExp('[{}]'), '');
  final base = plain.indexOf('|');
  final text = plain.replaceAll('|', '');
  final extent = plain.lastIndexOf('|');
  return TextEditingValue(
    text: text,
    selection: TextSelection(
      baseOffset: base,
      extentOffset: extent == base ? base : extent - 1,
    ),
    composing: start < 0
        ? TextRange.empty
        : TextRange(
            start: start,
            end: marked.replaceAll('|', '').indexOf('}') - 1,
          ),
  );
}

/// What stays in the field after each one of [changes], from the first of them,
/// which is what was there.
List<String> _typed(List<String> changes) {
  final typing = NoteTyping(LinkMarks(''));
  var now = _value(changes.first);
  return [
    for (final change in changes.skip(1))
      () {
        now = typing.formatEditUpdate(now, _value(change));
        final shown = shownArrows(now.text, typing.marks);
        final caret = now.selection.extentOffset;
        return '${shown.substring(0, caret)}|${shown.substring(caret)}';
      }(),
  ];
}

void main() {
  final full = 'x' * 20000;
  final almost = 'x' * 19999;

  for (final (name, changes, stays) in [
    ('a common letter comes in as it is', ['a|c', 'ab|c'], ['ab|c']),
    (
      'the parenthesis that closes a link puts the address away',
      ['[a](https://a.example.com|', '[a](https://a.example.com)|'],
      ['[a]↗|'],
    ),
    (
      'an address is put away when the caret leaves it',
      ['https://a.example.com|', 'https://a.example.com |'],
      ['[a.example.com]↗ |'],
    ),
    (
      'erasing puts nothing away',
      ['https://a.example.com  |', 'https://a.example.com |'],
      ['https://a.example.com |'],
    ),
    (
      'nothing is put away while a letter is composed, and then it is',
      [
        '[a](https://a.example.com)|',
        '[a](https://a.example.com){´}|',
        '[a](https://a.example.com)á|',
      ],
      ['[a](https://a.example.com)´|', '[a]↗á|'],
    ),
    (
      'a composition given up leaves what was there',
      ['a|', 'a{´}|', 'a|'],
      ['a´|', 'a|'],
    ),
    ('a full note takes no letter', ['$full|', '${full}y|'], ['$full|']),
    (
      'nor a composed one',
      ['$full|', '$full{´}|', '$fullá|'],
      ['$full´|', '$full|'],
    ),
    (
      'the composed letter comes in whole when it fits',
      ['$almost|', '$almost{´}|', '$almostá|'],
      ['$almost´|', '$almostá|'],
    ),
    ('a full note can be erased', ['$full|', '$almost|'], ['$almost|']),
  ]) {
    test(name, () => expect(_typed(changes), stays));
  }

  test('a composition that ends without a key is cut to what fits', () {
    final typing = NoteTyping(LinkMarks(''));
    final composing = typing.formatEditUpdate(
      _value('$almost|'),
      _value('$almost{ab}|'),
    );

    final ended = typing.finish(composing);

    expect(ended.text, '${almost}a');
    expect(ended.selection, const TextSelection.collapsed(offset: 20000));
    expect(typing.finish(ended), ended);
  });

  for (final (name, before, composed, caret, stays) in [
    ('after what is cut', '|$almost', '{ab}|$almost', 20001, 'a$almost|'),
    ('before what is cut', '$almost|', '$almost{ab}|', 0, '|${almost}a'),
    (
      'after an address put away',
      '[a](https://a.example.com)| fim',
      '[a](https://a.example.com){´}| fim',
      31,
      '[a]↗´ fim|',
    ),
    (
      'before it',
      '[a](https://a.example.com)|',
      '[a](https://a.example.com){´}|',
      2,
      '[a|]↗´',
    ),
    (
      'in it',
      '[a](https://a.example.com)|',
      '[a](https://a.example.com){´}|',
      10,
      '[a]↗´|',
    ),
  ]) {
    test('a composition that ends because the caret went $name leaves it '
        'there', () {
      final typing = NoteTyping(LinkMarks(''));
      final left = typing
          .formatEditUpdate(_value(before), _value(composed))
          .copyWith(
            selection: TextSelection.collapsed(offset: caret),
            composing: TextRange.empty,
          );

      final ended = typing.finish(left);

      expect(typing.isComposing, isFalse);
      final shown = shownArrows(ended.text, typing.marks);
      final at = ended.selection.extentOffset;
      expect('${shown.substring(0, at)}|${shown.substring(at)}', stays);
    });
  }

  test('what is changed in other ways goes as it is, and the typing after it '
      'is settled again', () {
    final typing = NoteTyping(LinkMarks(''));
    final (before, after) = (_value('$full|'), _value('${full}y|'));

    final let = typing.letThrough(() => typing.formatEditUpdate(before, after));

    expect(let, after);
    expect(typing.formatEditUpdate(before, after), before);
  });
}
