import 'package:flutter/semantics.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/tasks/due/task_label.dart';
import 'package:terminasks/domain/tasks/task_status.dart';

import '../../../support/look/today_scene.dart';
import '../../../support/oracle/measured_moment.dart';
import '../../../support/pump/pump_cards.dart';
import '../../../support/tasks/sample_task.dart';

void main() {
  testWidgets('a card is read by its label, and its buttons on their own', (
    tester,
  ) async {
    await pumpCards(tester, [measuredCard('essay')]);
    final task = todayScene().tasks.singleWhere((task) => task.id == 'essay');
    final category = todayScene().categories.singleWhere(
      (category) => category.id == task.categoryId,
    );

    expect(_labels(tester), [
      taskLabel(task, now: measuredMoment, category: category),
      'concluir: Entregar o trabalho de história',
      'mover para fazendo',
    ]);
  });

  testWidgets('the screen reader may give the focus to the card', (
    tester,
  ) async {
    var selects = 0;
    final focus = FocusNode();
    addTearDown(focus.dispose);
    await pumpCards(tester, [
      testCard(sampleTask(), focusNode: focus, onSelect: () => selects++),
    ]);
    final card = find.semantics.byLabel(RegExp('^Regar as plantas'));
    expect(
      card,
      isSemantics(isFocusable: true, isFocused: false, isButton: false),
    );

    card.evaluate().single.owner!.performAction(
      card.evaluate().single.id,
      SemanticsAction.focus,
    );
    await tester.pump();

    expect(focus.hasPrimaryFocus, isTrue);
    expect(selects, 1);
    expect(card, isSemantics(isFocusable: true, isFocused: true));
  });

  for (final (status, label, isToggled) in [
    (TaskStatus.todo, 'concluir: Regar as plantas', false),
    (TaskStatus.done, 'reabrir: Regar as plantas', true),
  ]) {
    testWidgets('the box of a task in ${status.code} is read as "$label"', (
      tester,
    ) async {
      var toggles = 0;
      await pumpCards(tester, [
        testCard(
          sampleTask().copyWith(status: status),
          onToggle: () => toggles++,
        ),
      ]);

      expect(
        find.semantics.byLabel(label),
        isSemantics(hasToggledState: true, isToggled: isToggled),
      );
      tester.semantics.tap(find.semantics.byLabel(label));
      expect(toggles, 1);
    });
  }

  testWidgets('the button of a task under way is read by where it goes', (
    tester,
  ) async {
    var moves = 0;
    await pumpCards(tester, [
      testCard(
        sampleTask().copyWith(status: TaskStatus.doing),
        isNarrow: true,
        onMoveOn: () => moves++,
      ),
    ]);

    tester.semantics.tap(find.semantics.byLabel('mover para feito'));

    expect(moves, 1);
  });
}

/// Everything that is read, in order.
List<String> _labels(WidgetTester tester) {
  return [
    for (final node in tester.semantics.simulatedAccessibilityTraversal())
      if (node.label.isNotEmpty) node.label,
  ];
}
