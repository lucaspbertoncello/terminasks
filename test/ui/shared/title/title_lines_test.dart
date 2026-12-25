import 'package:flutter_test/flutter_test.dart';

import '../../../support/title/title_lines_of.dart';

void main() {
  group('where a title may break:', () {
    // One letter of 10 px for each character, and never room for two pieces.
    for (final (text, pieces) in [
      ('a-b', ['a-', 'b']),
      ('a-1', ['a-', '1']),
      ('a-é', ['a-', 'é']),
      ('a--b', ['a-', '-', 'b']),
      ('a-(b', ['a-(b']),
      ('a?b', ['a?', 'b']),
      ('a?!b', ['a?!b']),
      ('a…b', ['a…', 'b']),
      ('a–b', ['a–', 'b']),
      ('a—b', ['a', '—', 'b']),
      ('a—(b', ['a', '—', '(b']),
      ('1/2', ['1/2']),
      ('a.b', ['a.b']),
      ('a\u00A0b', ['a\u00A0b']),
      ('a  b', ['a', 'b']),
    ]) {
      test('"$text"', () {
        final lines = titleLinesOf(
          text,
          width: 1,
          letter: 10,
          splitsWords: false,
        );

        expect(lines, pieces);
      });
    }
  });

  group('a title that ends in a short word', () {
    test('is broken again only when it has four pieces', () {
      expect(titleLinesOf('aaaa bbbb c', width: 90, letter: 10), [
        'aaaa bbbb',
        'c',
      ]);
      expect(titleLinesOf('aa a bbbb c', width: 90, letter: 10), [
        'aa a',
        'bbbb c',
      ]);
    });

    test('is not broken again when a word does not fit on a line', () {
      expect(titleLinesOf('aaaaaaaaaaaa bb c dd e', width: 100, letter: 10), [
        'aaaaaaaaaa',
        'aa bb c dd',
        'e',
      ]);
    });

    test('has a last word that is not short from a third of the line on', () {
      expect(titleLinesOf('aa a bbbb ccc', width: 90, letter: 10), [
        'aa a bbbb',
        'ccc',
      ]);
    });

    test('stays as it is when there is no other way to break it', () {
      expect(
        titleLinesOf('aaaaaaaa bbbbbbbb cccccccc d', width: 90, letter: 10),
        ['aaaaaaaa', 'bbbbbbbb', 'cccccccc', 'd'],
      );
    });

    test('is broken again even if that word has to stay alone', () {
      const text = 'jantar mês a Devolver documentação só';

      expect(titleLinesOf(text, width: 124, letter: 9.6), [
        'jantar mês',
        'a Devolver',
        'documentação',
        'só',
      ]);
    });

    test('has its last four lines broken again, and no other', () {
      expect(
        titleLinesOf(
          'aaaa bbbb cc ddddddddd ee f gggg h',
          width: 90,
          letter: 10,
        ),
        [
          // With 'bbbb' on the second line, these two would be more even.
          'aaaa bbbb',
          'cc',
          'ddddddddd',
          'ee f',
          'gggg h',
        ],
      );
      expect(
        titleLinesOf(
          'aaaaaaaaa bbbb cccc dd eeeeeee f g',
          width: 90,
          letter: 10,
        ),
        ['aaaaaaaaa', 'bbbb', 'cccc dd', 'eeeeeee', 'f g'],
      );
    });

    test('is broken again as if it ended on the last line it may have', () {
      final lines = titleLinesOf(
        'aa a bbbb c dddddddddddd',
        width: 90,
        letter: 10,
        splitsWords: false,
        maxLines: 2,
      );

      expect(lines, ['aa a', 'bbbb c…']);
    });
  });

  group('a title that goes on after its last line', () {
    test('does not lose letters when the ellipsis fits exactly', () {
      final lines = titleLinesOf('aaa bbb', width: 40, letter: 10, maxLines: 1);

      expect(lines, ['aaa…']);
    });

    test('is only the ellipsis when nothing else fits', () {
      final lines = titleLinesOf('aaa bbb', width: 10, letter: 10, maxLines: 1);

      expect(lines, ['…']);
    });

    test('has no ellipsis when it ends on that line', () {
      final lines = titleLinesOf('aaa bbb', width: 30, letter: 10, maxLines: 2);

      expect(lines, ['aaa', 'bbb']);
    });
  });

  test('an empty title is one empty line', () {
    expect(titleLinesOf('', width: 90, letter: 10), ['']);
    expect(titleLinesOf('', width: 90, letter: 10, maxLines: 1), ['']);
  });

  test('a title of one piece is one line', () {
    expect(titleLinesOf('a', width: 90, letter: 10), ['a']);
  });

  test('a title as wide as the line fits, whatever the rounding', () {
    // Three times a tenth is a hair more than three tenths.
    expect(titleLinesOf('a b', width: 0.3, letter: 0.1), ['a b']);
  });

  test('so does the part of a word that is as wide as the line', () {
    expect(titleLinesOf('abcd', width: 0.3, letter: 0.1), ['abc', 'd']);
  });

  test('with less room than a letter, there is one on each line', () {
    expect(titleLinesOf('abc d', width: 5, letter: 10), ['a', 'b', 'c', 'd']);
    expect(titleLinesOf('ab', width: 0, letter: 10), ['a', 'b']);
  });

  test('a letter made of many codes is never divided', () {
    expect(titleLinesOf('👩‍🚀👩‍🚀👩‍🚀', width: 20, letter: 10), [
      '👩‍🚀👩‍🚀',
      '👩‍🚀',
    ]);
  });
}
