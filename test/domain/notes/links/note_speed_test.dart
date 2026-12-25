import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/notes/lines/writing_lines.dart';
import 'package:terminasks/domain/notes/links/fold_links.dart';
import 'package:terminasks/domain/notes/links/link_marks.dart';
import 'package:terminasks/domain/notes/links/note_length.dart';
import 'package:terminasks/domain/notes/links/type_in_note.dart';

import '../../../support/notes/shown_arrows.dart';

/// The best time of five that [run] takes, after one that is not measured.
Duration _bestOfFive(void Function() run) {
  run();
  final times = [for (var turn = 0; turn < 5; turn++) _timeOf(run)]..sort();
  return times.first;
}

Duration _timeOf(void Function() run) {
  final watch = Stopwatch()..start();
  run();
  return watch.elapsed;
}

void main() {
  // The only test of the rules with a real clock: both run at each letter.
  final marks = LinkMarks('');
  final links = [
    for (var link = 0; link < 200; link++)
      '- item [nota $link](https://a.example.com/$link)',
  ].join('\n');
  final alone = [
    for (var link = 0; link < 20; link++) 'https://b.example.com/$link',
  ].join('\n');
  final stored = foldLinks(links, marks);
  final plain = 19000 - storedLength('$stored\n$alone\n', marks);
  final text = '$stored\n$alone\n${'casa ' * (plain ~/ 5)}';
  const limit = Duration(milliseconds: 50);

  test('the note has 200 links put away and 20 addresses to put', () {
    expect(storedLength(text, marks), closeTo(19000, 5));
    expect(addressesIn(text, marks), hasLength(200));
  });

  test('a letter goes in a long note in less than 50 ms', () {
    String? after;
    final best = _bestOfFive(() {
      after = typeInNote(
        text,
        start: text.length,
        end: text.length,
        inserted: 'a',
        marks: marks,
      )?.text;
    });

    expect(addressesIn(after ?? '', marks), hasLength(220));
    expect(best, lessThan(limit));
  });

  test('the lines of a long note are told in less than 50 ms', () {
    var lines = 0;
    final best = _bestOfFive(() => lines = writingLines(text, marks).length);

    expect(lines, 221);
    expect(best, lessThan(limit));
  });
}
