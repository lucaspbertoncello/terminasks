import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/pump/pump_choice_list.dart';
import '../../../support/pump/pump_popover.dart';

final Finder _bar = find.byKey(const ValueKey('scrollbar'));

// From the border to the name: 4, then 10, the mark in whole pixels, and 10.
const double _beforeName = 4 + 10 + 23 + 10;
const double _afterName = 10 + 4;

/// Whether the line [index] is whole in the list, inside its border.
bool _isInSight(WidgetTester tester, int index) {
  final list = tester.getRect(popoverPanel).deflate(1);
  final line = tester.getRect(choiceAt(index));
  return line.top >= list.top && line.bottom <= list.bottom;
}

void main() {
  testWidgets('it is as wide as its longest line, and each one is 28 high', (
    tester,
  ) async {
    await pumpChoicesInPopover(
      tester,
      choiceList(['raiz', 'viagem de julho, com os avós/', 'casa/']),
    );

    final list = tester.getRect(popoverPanel);
    final name = tester.getSize(find.text('viagem de julho, com os avós/'));
    expect(
      list.width,
      moreOrLessEquals(2 + _beforeName + name.width + _afterName, epsilon: 1),
    );
    expect(list.height, 2 + 8 + 3 * 28);
    for (var index = 0; index < 3; index++) {
      expect(
        tester.getRect(choiceAt(index)),
        Rect.fromLTWH(
          list.left + 5,
          list.top + 5 + 28 * index,
          list.width - 10,
          28,
        ),
      );
    }
    expect(tester.getSize(_bar), Size.zero);
  });

  testWidgets('a name that does not fit in the most it can be is cut', (
    tester,
  ) async {
    final long = 'a' * 60;
    await pumpChoicesInPopover(tester, choiceList(['raiz', long]));

    // The most, and the border.
    expect(tester.getSize(popoverPanel).width, 362);
    final name = tester.widget<Text>(find.text(long));
    expect(name.overflow, TextOverflow.ellipsis);
    expect(
      tester.getRect(find.text(long)).right,
      tester.getRect(popoverPanel).right - 1 - _afterName,
    );
  });

  testWidgets('past 260 it scrolls, with the bar against the border', (
    tester,
  ) async {
    await pumpChoicesInPopover(
      tester,
      choiceList(choiceNames(15)),
      minWidth: 200,
    );

    final list = tester.getRect(popoverPanel);
    expect(list.size, const Size(200, 260));
    expect(
      tester.getRect(_bar),
      Rect.fromLTRB(
        list.right - 12,
        list.top + 1,
        list.right - 1,
        list.bottom - 1,
      ),
    );
    expect(tester.getSize(choiceAt(0)).width, 179);
  });

  testWidgets('the bar does not take room from the longest name', (
    tester,
  ) async {
    const long = 'uma pasta com o nome comprido/';
    await pumpChoicesInPopover(tester, choiceList([...choiceNames(14), long]));

    final list = tester.getRect(popoverPanel);
    final name = tester.renderObject<RenderBox>(find.text(long));
    expect(
      list.width,
      moreOrLessEquals(
        2 + _beforeName + name.size.width + _afterName + 11,
        epsilon: 1,
      ),
    );
    expect(
      name.size.width,
      moreOrLessEquals(name.getMaxIntrinsicWidth(double.infinity), epsilon: 1),
    );
  });

  testWidgets('of 15, the last one that is chosen is in sight as it opens', (
    tester,
  ) async {
    await pumpChoicesInPopover(tester, choiceList(choiceNames(15), chosen: 14));

    expect(focusedChoice(tester), 14);
    expect(_isInSight(tester, 14), isTrue);
    expect(_isInSight(tester, 0), isFalse);
  });

  testWidgets('and the first one too, at the top', (tester) async {
    await pumpChoicesInPopover(tester, choiceList(choiceNames(15)));

    expect(
      tester.getRect(choiceAt(0)).top,
      tester.getRect(popoverPanel).top + 5,
    );
  });

  for (final (name, key) in [
    ('down', LogicalKeyboardKey.arrowDown),
    ('up', LogicalKeyboardKey.arrowUp),
  ]) {
    testWidgets('each arrow $name brings its line into sight, all around', (
      tester,
    ) async {
      await pumpChoicesInPopover(
        tester,
        choiceList(choiceNames(15), chosen: 7),
      );
      final visited = <int?>{};

      for (var press = 0; press < 15; press++) {
        await tester.sendKeyEvent(key);
        await tester.pump();
        final at = focusedChoice(tester);
        visited.add(at);
        expect(_isInSight(tester, at ?? -1), isTrue, reason: 'line $at');
      }

      expect(visited, hasLength(15));
    });
  }
}
