import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/look/notes_scene.dart';
import '../../../support/look/shown_lines.dart';
import '../../../support/pump/pump_note_reading.dart';

/// Where a click goes, on the note `moving` of the scene.
typedef _At = Offset Function(WidgetTester tester);

_At _on(int line, int unit) {
  return (tester) => letterAt(tester, line, unit);
}

const Offset _beside = Offset(40, 0);
const Offset _besideALine = Offset(300, 28);
const Offset _belowTheText = Offset(100, 560);
const Offset _overTheText = Offset(100, 6);
const Offset _outOfTheReading = Offset(540, 300);

void main() {
  final body = notesScene().bodies['moving']!;

  Future<ReadingCalls> pump(WidgetTester tester) async {
    final calls = ReadingCalls();
    await pumpNoteReading(tester, body, calls: calls);
    return calls;
  }

  /// What was asked, in one line.
  String said(ReadingCalls calls) {
    return 'turned ${calls.toggled}, opened ${calls.opened}, '
        'wrote ${calls.edited}';
  }

  for (final (name, at, asked) in [
    ('the first link', _on(4, 21), 'turned [], opened [0], wrote []'),
    ('the last link', _on(10, 3), 'turned [], opened [3], wrote []'),
    ('the link of a done line', _on(5, 20), 'turned [], opened [1], wrote []'),
    ('an open box', _on(3, 1), 'turned [3], opened [], wrote []'),
    (
      'the last letter of an open line',
      _on(3, 20),
      'turned [3], opened [], wrote []',
    ),
    ('a done box', _on(5, 1), 'turned [5], opened [], wrote []'),
    (
      'the letters of a done line',
      _on(5, 6),
      'turned [], opened [], wrote [5]',
    ),
    ('the first line', _on(0, 4), 'turned [], opened [], wrote [0]'),
    (
      'the second part of a broken line',
      _on(2, 52),
      'turned [], opened [], wrote [2]',
    ),
    (
      'the void beside a line',
      (WidgetTester _) => _besideALine,
      'turned [], opened [], wrote [null]',
    ),
    (
      'the void below the text',
      (WidgetTester _) => _belowTheText,
      'turned [], opened [], wrote [null]',
    ),
    (
      'the void over the text',
      (WidgetTester _) => _overTheText,
      'turned [], opened [], wrote [null]',
    ),
  ]) {
    testWidgets('a click on $name: $asked', (tester) async {
      final calls = await pump(tester);

      await tester.tapAt(at(tester), kind: PointerDeviceKind.mouse);

      expect(said(calls), asked);
    });
  }

  for (final (name, from, to, asked) in [
    (
      'a line to the void',
      _on(0, 4),
      (WidgetTester _) => _belowTheText,
      'turned [], opened [], wrote [null]',
    ),
    (
      'a line to another one',
      _on(0, 4),
      _on(1, 4),
      'turned [], opened [], wrote [null]',
    ),
    (
      'a line to an open one',
      _on(1, 4),
      _on(3, 4),
      'turned [], opened [], wrote [null]',
    ),
    (
      'the void to a line',
      (WidgetTester _) => _belowTheText,
      _on(0, 4),
      'turned [], opened [], wrote [null]',
    ),
    (
      'a letter to another one of its line',
      _on(2, 4),
      _on(2, 52),
      'turned [], opened [], wrote [2]',
    ),
    (
      'a line to out of the reading',
      _on(0, 4),
      (WidgetTester _) => _outOfTheReading,
      'turned [], opened [], wrote []',
    ),
    (
      'a link to the void',
      _on(4, 21),
      (WidgetTester _) => _belowTheText,
      'turned [], opened [], wrote []',
    ),
    (
      'a link to its own line',
      _on(4, 21),
      _on(4, 5),
      'turned [], opened [], wrote []',
    ),
    (
      'an open line to a done one',
      _on(3, 4),
      _on(5, 6),
      'turned [], opened [], wrote []',
    ),
    (
      'an open line to its end',
      _on(3, 4),
      _on(3, 20),
      'turned [3], opened [], wrote []',
    ),
    (
      'a done box to the void',
      _on(5, 1),
      (WidgetTester _) => _belowTheText,
      'turned [], opened [], wrote []',
    ),
  ]) {
    testWidgets('from $name: $asked', (tester) async {
      final calls = await pump(tester);

      final mouse = await tester.startGesture(
        from(tester),
        kind: PointerDeviceKind.mouse,
      );
      // Longer than a short press takes.
      await tester.pump(const Duration(seconds: 1));
      await mouse.moveTo(to(tester));
      await mouse.up();

      expect(said(calls), asked);
    });
  }

  for (final (name, body, from) in [
    ('an open box', '[ ] ${'- ' * 24}fim', 1),
    ('a link', '${'a ' * 20}[cem dez dias](https://example.com)', 41),
  ]) {
    testWidgets('$name in two lines counts from one to the other, and not in '
        'the void beside its end', (tester) async {
      final calls = ReadingCalls();
      await pumpNoteReading(tester, body, calls: calls);
      final [_, second] = shownLines(shownTexts(tester).single);

      for (final (place, count) in [
        (second.place.centerRight + _beside, 0),
        (second.place.center, 1),
      ]) {
        final mouse = await tester.startGesture(
          letterAt(tester, 0, from),
          kind: PointerDeviceKind.mouse,
        );
        await mouse.moveTo(place);
        await mouse.up();
        expect([...calls.toggled, ...calls.opened], hasLength(count));
      }
      expect(calls.edited, isEmpty);
    });
  }
}
