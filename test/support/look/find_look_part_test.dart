import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../pump/pump_themed.dart';
import 'find_look_part.dart';
import 'today_look.dart';

void main() {
  final look = TodayLook.read('board');
  // The only state with a bar of the whole board.
  final smallest = TodayLook.read('boardSmallest');

  testWidgets('a part is found by its keys, one inside the other', (
    tester,
  ) async {
    await _pump(tester, [
      _keyed(['card:essay', 'move', 'name'], width: 1),
      _keyed(['card:books', 'move', 'name'], width: 2),
      _keyed(['name'], width: 3),
    ]);

    final found = findLookPart(tester, look, 'card:books/move/name');

    expect(found.single.rect.width, 2);
  });

  testWidgets('the title of a card is not that of its column', (tester) async {
    await _pump(tester, [
      _keyed(['column:todo', 'card:essay', 'title']),
    ]);

    expect(findLookPart(tester, look, 'column:todo/title'), isEmpty);
    expect(findLookPart(tester, look, 'card:essay/title'), hasLength(1));
  });

  testWidgets('the bar of a column is not that of the board', (tester) async {
    await _pump(tester, [
      _keyed(['board', 'column:todo', 'scrollbar']),
    ]);

    expect(findLookPart(tester, smallest, 'board/scrollbar'), isEmpty);
  });

  testWidgets('any other key in between hides a part', (tester) async {
    await _pump(tester, [
      _keyed(['card:essay', 'wrapper', 'title']),
    ]);

    expect(findLookPart(tester, look, 'card:essay/title'), isEmpty);
  });

  testWidgets('a part may be drawn inside its neighbor, as in today\'s app', (
    tester,
  ) async {
    await _pump(tester, [
      _keyed(['date', 'weekday', 'today']),
    ]);

    expect(findLookPart(tester, look, 'date/today'), hasLength(1));
    expect(findLookPart(tester, look, 'date/weekday'), hasLength(1));
  });

  testWidgets('a part of the one in between is not one of the outer', (
    tester,
  ) async {
    final list = TodayLook.read('routines', file: 'command_look.json');
    await _pump(tester, [
      _keyed(['routines', 'title'], width: 1),
      _keyed(['routines', 'routine:walk', 'title'], width: 2),
    ]);

    final found = findLookPart(tester, list, 'routines/title');

    expect(found.single.rect.width, 1);
  });

  testWidgets('a part is looked for only within a key, also when it is the '
      'part itself', (tester) async {
    final note = TodayLook.read('note', file: 'notes_look.json');
    await _pump(tester, [
      _keyed(['card:essay', 'title'], width: 1),
      _keyed(['notes', 'title'], width: 2),
    ]);

    List<double> widthsOf(String path, {Key? within}) => [
      for (final found in findLookPart(tester, note, path, within: within))
        found.rect.width,
    ];

    expect(widthsOf('title'), [1, 2]);
    expect(widthsOf('title', within: const ValueKey('notes')), [2]);
    expect(widthsOf('notes', within: const ValueKey('notes')), [2]);
    expect(widthsOf('title', within: const ValueKey('gone')), isEmpty);
  });

  testWidgets('a piece of a text is looked for only within a key', (
    tester,
  ) async {
    final text = look.parts['card:filter/extra']!.text!;
    Widget due(String card) => KeyedSubtree(
      key: ValueKey(card),
      child: Text(text, key: const ValueKey('due')),
    );
    await _pump(tester, [
      due('card:filter'),
      KeyedSubtree(key: const ValueKey('copy'), child: due('card:filter')),
    ]);

    int placesOf({Key? within}) =>
        findLookPart(tester, look, 'card:filter/extra', within: within).length;

    expect(placesOf(), 2);
    expect(placesOf(within: const ValueKey('copy')), 1);
  });

  testWidgets('every place of a part is found, but not offstage', (
    tester,
  ) async {
    await _pump(tester, [
      _keyed(['filterLabel']),
      _keyed(['filterLabel']),
      Offstage(child: _keyed(['filterLabel'])),
    ]);

    expect(findLookPart(tester, look, 'filterLabel'), hasLength(2));
  });

  testWidgets('the rectangle is the one on the screen', (tester) async {
    await _pump(tester, [
      const SizedBox(height: 10),
      Transform.translate(
        offset: const Offset(3, 0),
        child: _keyed(['filterLabel'], width: 5),
      ),
    ]);

    expect(
      findLookPart(tester, look, 'filterLabel').single.rect,
      const Rect.fromLTWH(3, 10, 5, 4),
    );
  });
}

/// A small box inside [keys], the first one outermost.
Widget _keyed(List<String> keys, {double width = 4}) {
  return keys.reversed.fold(
    SizedBox(width: width, height: 4),
    (child, key) => KeyedSubtree(key: ValueKey(key), child: child),
  );
}

Future<void> _pump(WidgetTester tester, List<Widget> children) {
  return pumpThemed(
    tester,
    Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      // In a row of their own, two of them may have the same key.
      children: [
        for (final child in children) Row(children: [child]),
      ],
    ),
  );
}
