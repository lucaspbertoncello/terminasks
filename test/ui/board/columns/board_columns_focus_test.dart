import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/tasks/task_status.dart';

import '../../../support/input/click_on.dart';
import '../../../support/input/focused_card.dart';
import '../../../support/input/press_tab.dart';
import '../../../support/pump/pump_cards.dart';
import '../../../support/pump/pump_columns.dart';
import '../../../support/tasks/board_column_of.dart';

void main() {
  testWidgets('Tab goes through all of a column before the next one', (
    tester,
  ) async {
    await pumpBoardColumns(
      tester,
      testBoard([
        // The second card of each column starts at another height.
        boardColumnOf(TaskStatus.todo, 'a', 2, description: 'No mercado.'),
        boardColumnOf(TaskStatus.doing, 'b', 2),
      ]),
    );

    final reached = <String>[];
    for (var tabs = 0; tabs < 12; tabs++) {
      await pressTab(tester);
      final card = focusedCard();
      if (reached.isEmpty || reached.last != card) {
        reached.add(card);
      }
    }

    expect(reached, ['a0', 'a1', 'b0', 'b1']);
  });

  testWidgets('a card in a column out of sight is brought sideways too', (
    tester,
  ) async {
    await pumpBoardColumns(
      tester,
      testBoard([
        for (final (index, status) in TaskStatus.values.indexed)
          boardColumnOf(status, 'c$index', 1),
      ]),
      physicalSize: const Size(980, 393),
    );
    await clickOn(tester, cardPart('c00', 'title'));
    await tester.pump();

    while (focusedCard() != 'c30') {
      await pressTab(tester);
    }
    await tester.pump();

    expect(tester.getRect(cardPart('c30')).right, lessThanOrEqualTo(980));
  });
}
