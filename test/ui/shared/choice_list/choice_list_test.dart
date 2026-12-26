import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/shared/choice_list/choice_list.dart';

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

  testWidgets('the folder of a choice comes before its name, also for the '
      'screen reader', (tester) async {
    await pumpChoiceList(tester, _folded());

    expect(find.text('casa/'), findsOneWidget);
    // As far from it as the name is from the mark, as today.
    expect(
      tester.getRect(find.byKey(const ValueKey('folder'))).right + 10,
      tester.getRect(find.text('mudança')).left,
    );
    expect(
      tester.getSemantics(choiceAt(1)),
      isSemantics(label: 'casa/mudança'),
    );
  });

  testWidgets('the line that creates comes last, and the arrows reach it going '
      'around', (tester) async {
    var created = 0;
    await pumpChoiceList(tester, _folded(onCreate: () => created++));

    await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);

    expect(created, 1);
    expect(
      tester.getRect(find.byKey(const ValueKey('create'))).top,
      greaterThan(tester.getRect(choiceAt(1)).bottom),
    );
  });

  testWidgets('it opens on the line that creates when that is the chosen '
      'one', (tester) async {
    var created = 0;
    await pumpChoiceList(
      tester,
      _folded(isCreateChosen: true, onCreate: () => created++),
    );

    await tester.sendKeyEvent(LogicalKeyboardKey.space);

    expect(created, 1);
  });
}

/// A list with a choice of a folder and the line that creates.
ChoiceList _folded({bool isCreateChosen = false, VoidCallback? onCreate}) {
  return ChoiceList(
    choices: const [
      (value: null, folder: null, label: 'nenhuma'),
      (value: 'moving', folder: 'casa', label: 'mudança'),
    ],
    chosen: isCreateChosen ? 'drawn' : null,
    maxWidth: 360,
    onChoose: (_) {},
    onClose: () {},
    create: (
      label: 'criar',
      isChosen: isCreateChosen,
      onPressed: onCreate ?? () {},
    ),
  );
}
