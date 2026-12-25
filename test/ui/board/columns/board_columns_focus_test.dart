import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/board/board_columns.dart';
import 'package:terminasks/domain/tasks/task_status.dart';
import 'package:terminasks/ui/board/focus/card_focus_node.dart';

import '../../../support/input/click_on.dart';
import '../../../support/input/press_tab.dart';
import '../../../support/pump/pump_cards.dart';
import '../../../support/pump/pump_columns.dart';
import '../../../support/tasks/tasks_in_a_row.dart';

const Size _low = Size(1400, 500);

void main() {
  testWidgets('Tab goes through all of a column before the next one', (
    tester,
  ) async {
    await pumpBoardColumns(
      tester,
      testBoard([
        // The second card of each column starts at another height.
        _column(TaskStatus.todo, 'a', 2, description: 'No mercado.'),
        _column(TaskStatus.doing, 'b', 2),
      ]),
    );

    final reached = <String>[];
    for (var tabs = 0; tabs < 12; tabs++) {
      await pressTab(tester);
      final card = _focusedCard();
      if (reached.isEmpty || reached.last != card) {
        reached.add(card);
      }
    }

    expect(reached, ['a0', 'a1', 'b0', 'b1']);
  });

  group('with two columns that scroll', () {
    late Map<String, CardFocusNode> nodes;
    setUp(() {
      nodes = {
        for (final id in ['a0', 'a9', 'b0']) id: CardFocusNode(),
      };
    });
    tearDown(() {
      for (final node in nodes.values) {
        node.dispose();
      }
    });

    Future<void> show(WidgetTester tester) => pumpBoardColumns(
      tester,
      testBoard(
        [_column(TaskStatus.todo, 'a', 10), _column(TaskStatus.doing, 'b', 10)],
        cardBuilder: (task, {required isNarrow}) =>
            testCard(task, key: ValueKey(task.id), focusNode: nodes[task.id]),
      ),
      physicalSize: _low,
    );

    testWidgets('Shift and Tab from the first card of the second one shows the '
        'last of the first', (tester) async {
      await show(tester);
      await pressTab(tester);
      nodes['b0']!.requestFocus();
      await tester.pump();
      expect(_isWhole(tester, 'a9', 'todo'), isFalse);

      await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
      await pressTab(tester);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
      await tester.pump();

      expect(_focusedCard(), 'a9');
      expect(_isWhole(tester, 'a9', 'todo'), isTrue);
    });

    testWidgets('Tab from the last card of the first one shows the first of '
        'the second, which was scrolled to its end', (tester) async {
      await show(tester);
      await pressTab(tester);
      nodes['a9']!.requestFocus();
      await tester.pump();
      _scrollToEnd(tester, 'b0');
      await tester.pump();
      expect(_isWhole(tester, 'b0', 'doing'), isFalse);

      // Its box, its button and the next card.
      for (var tabs = 0; tabs < 3; tabs++) {
        await pressTab(tester);
      }
      await tester.pump();

      expect(_focusedCard(), 'b0');
      expect(_isWhole(tester, 'b0', 'doing'), isTrue);
    });

    testWidgets('a card focused by the app after a key is shown whole', (
      tester,
    ) async {
      await show(tester);
      await pressTab(tester);

      nodes['a9']!.requestFocus();
      await tester.pump();
      await tester.pump();

      expect(_isWhole(tester, 'a9', 'todo'), isTrue);
    });

    testWidgets('a card focused quietly leaves the column where it is', (
      tester,
    ) async {
      await show(tester);
      await pressTab(tester);
      final top = tester.getTopLeft(cardPart('a9'));

      nodes['a9']!.requestQuietly();
      await tester.pump();
      await tester.pump();

      expect(_focusedCard(), 'a9');
      expect(tester.getTopLeft(cardPart('a9')), top);
    });

    testWidgets('and is shown whole the next time the keyboard goes there', (
      tester,
    ) async {
      await show(tester);
      await pressTab(tester);
      nodes['a9']!.requestQuietly();
      await tester.pump();

      // To its box and back.
      await pressTab(tester);
      _scrollToStart(tester, 'a9');
      await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
      await pressTab(tester);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
      await tester.pump();

      expect(nodes['a9']!.hasPrimaryFocus, isTrue);
      expect(_isWhole(tester, 'a9', 'todo'), isTrue);
    });

    testWidgets('a card that the mouse presses stays where it is', (
      tester,
    ) async {
      await show(tester);
      // The last one in sight is cut by the foot of the column.
      final cut = [for (var index = 0; index < 10; index++) 'a$index']
          .firstWhere((id) => !_isWhole(tester, id, 'todo'));
      final top = tester.getTopLeft(cardPart(cut));

      await tester.tapAt(
        top + const Offset(60, 4),
        kind: PointerDeviceKind.mouse,
      );
      await tester.pump();
      await tester.pump();

      expect(_focusedCard(), cut);
      expect(tester.getTopLeft(cardPart(cut)), top);
    });
  });

  testWidgets('a card in a column out of sight is brought sideways too', (
    tester,
  ) async {
    await pumpBoardColumns(
      tester,
      testBoard([
        for (final (index, status) in TaskStatus.values.indexed)
          _column(status, 'c$index', 1),
      ]),
      physicalSize: const Size(980, 393),
    );
    await clickOn(tester, cardPart('c00', 'title'));
    await tester.pump();

    while (_focusedCard() != 'c30') {
      await pressTab(tester);
    }
    await tester.pump();

    expect(tester.getRect(cardPart('c30')).right, lessThanOrEqualTo(980));
  });
}

/// The column of [status] with [count] tasks, called [name] and a number.
BoardColumn _column(
  TaskStatus status,
  String name,
  int count, {
  String description = '',
}) {
  return (
    status: status,
    tasks: tasksInARow(status, count, name: name, description: description),
  );
}

/// The task of the card with the focus, in it or in one of its buttons.
String _focusedCard() {
  String? id;
  FocusManager.instance.primaryFocus!.context!.visitAncestorElements((at) {
    if (at.widget.key case ValueKey<String>(:final value)
        when value.startsWith('card:')) {
      id = value.substring('card:'.length);
    }
    return id == null;
  });
  return id!;
}

/// Whether the card [id] is all inside the border of the column [code].
bool _isWhole(WidgetTester tester, String id, String code) {
  final card = tester.getRect(cardPart(id));
  final column = tester
      .getRect(find.byKey(ValueKey('column:$code')))
      .deflate(8);
  return card.top >= column.top && card.bottom <= column.bottom;
}

void _scrollToStart(WidgetTester tester, String cardId) {
  Scrollable.of(tester.element(cardPart(cardId))).position.jumpTo(0);
}

void _scrollToEnd(WidgetTester tester, String cardId) {
  final position = Scrollable.of(tester.element(cardPart(cardId))).position;
  position.jumpTo(position.maxScrollExtent);
}
