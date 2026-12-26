import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/input/click_on.dart';
import '../../../support/input/press_with_shift.dart';
import '../../../support/pump/pump_choice_list.dart';

void main() {
  testWidgets('it opens with the focus on the one that is chosen', (
    tester,
  ) async {
    await pumpChoiceList(tester, choiceList(choiceNames(4), chosen: 2));

    expect(focusedChoice(tester), 2);
  });

  testWidgets('the arrows go around, and choose nothing', (tester) async {
    final chosen = <String?>[];
    await pumpChoiceList(
      tester,
      choiceList(choiceNames(3), chosen: 1, onChoose: chosen.add),
    );
    final visited = <int?>[];

    for (final key in [
      LogicalKeyboardKey.arrowDown,
      LogicalKeyboardKey.arrowDown,
      LogicalKeyboardKey.arrowUp,
    ]) {
      await tester.sendKeyEvent(key);
      await tester.pump();
      visited.add(focusedChoice(tester));
    }

    expect(visited, [2, 0, 2]);
    expect(chosen, isEmpty);
  });

  for (final (name, key) in [
    ('Enter', LogicalKeyboardKey.enter),
    ('Space', LogicalKeyboardKey.space),
  ]) {
    testWidgets('$name chooses the one that has the focus', (tester) async {
      final chosen = <String?>[];
      await pumpChoiceList(
        tester,
        choiceList(choiceNames(3), onChoose: chosen.add),
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pump();

      await tester.sendKeyEvent(key);

      expect(chosen, ['opção 1']);
    });
  }

  testWidgets('a click chooses, also the one of nothing', (tester) async {
    final chosen = <String?>[];
    await pumpChoiceList(
      tester,
      choiceList(choiceNames(3), chosen: 1, onChoose: chosen.add),
    );

    await clickOn(tester, choiceAt(2));
    await clickOn(tester, choiceAt(0));

    expect(chosen, ['opção 2', null]);
  });

  testWidgets('Tab and Shift+Tab ask to close it, and the focus does not go by '
      'itself', (tester) async {
    var closes = 0;
    await pumpChoiceList(
      tester,
      choiceList(choiceNames(3), onClose: () => closes++),
    );

    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    expect(closes, 1);
    await pressWithShift(tester, LogicalKeyboardKey.tab);
    expect(closes, 2);

    await tester.pump();
    expect(focusedChoice(tester), 0);
  });

  testWidgets('held, they ask once', (tester) async {
    var closes = 0;
    await pumpChoiceList(
      tester,
      choiceList(choiceNames(3), onClose: () => closes++),
    );

    await tester.sendKeyDownEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyRepeatEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.tab);
    await tester.pump();

    expect(closes, 1);
    expect(focusedChoice(tester), 0);
  });

  testWidgets('the screen reader hears each name, and which one is chosen', (
    tester,
  ) async {
    await pumpChoiceList(tester, choiceList(choiceNames(2), chosen: 1));

    for (final (index, name) in choiceNames(2).indexed) {
      expect(
        tester.getSemantics(choiceAt(index)),
        isSemantics(
          label: name,
          isInMutuallyExclusiveGroup: true,
          hasCheckedState: true,
          isChecked: index == 1,
        ),
      );
    }
  });
}
