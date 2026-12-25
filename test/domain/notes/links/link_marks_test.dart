import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/notes/links/link_marks.dart';

import '../../../support/notes/all_marks.dart';

void main() {
  test('an address has always the same mark, and another one has another', () {
    final marks = LinkMarks('');
    final first = marks.markOf('https://a.example.com');
    final second = marks.markOf('https://b.example.com');

    expect(first, '\uE000');
    expect(second, '\uE001');
    expect(marks.markOf('https://a.example.com'), first);
  });

  test('a mark tells its address, and any other character tells none', () {
    final marks = LinkMarks('\uE000');
    final mark = marks.markOf('https://a.example.com') ?? '';

    expect(marks.addressOf(mark), 'https://a.example.com');
    expect(marks.addressOf('\uE000'), isNull);
    expect(marks.addressOf('a'), isNull);
    expect(marks.addressOf('↗'), isNull);
  });

  test('a character that is already in the note is never given', () {
    final marks = LinkMarks('a\uE000b\uE001 \uE003');

    expect(marks.markOf('https://a.example.com'), '\uE002');
    expect(marks.markOf('https://b.example.com'), '\uE004');
  });

  test('the last character is given, and after it there is none left', () {
    final marks = LinkMarks(allMarks.substring(0, allMarks.length - 1));

    expect(marks.markOf('https://a.example.com'), '\uF8FF');
    expect(marks.markOf('https://b.example.com'), isNull);
    expect(marks.markOf('https://a.example.com'), '\uF8FF');
  });

  test('with every character in the note there is no mark to give', () {
    expect(allMarks, hasLength(6400));
    expect(LinkMarks(allMarks).markOf('https://a.example.com'), isNull);
  });

  test('from what comes from outside, only the known marks are taken out', () {
    final marks = LinkMarks('');
    final mark = marks.markOf('https://a.example.com');

    expect(marks.cleaned('um$mark dois\uE005$mark'), 'um dois\uE005');
  });

  test('what came from outside is never given', () {
    final marks = LinkMarks('')..cleaned('\uE000 \uE001');

    expect(marks.markOf('https://a.example.com'), '\uE002');
  });
}
