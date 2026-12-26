import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/tasks/task_status.dart';
import 'package:terminasks/ui/shared/scroll/scroll_to_show.dart';

import '../../../support/pump/pump_cards.dart';
import '../../../support/pump/pump_columns.dart';
import '../../../support/tasks/tasks_in_a_row.dart';

const Duration _time = Duration(milliseconds: 200);
const Curve _follow = Cubic(0.2, 0.8, 0.2, 1);

/// A window in which the last column is out of sight, with ten cards in each of
/// the four, called after the column: `todo0`, `todo1`...
Future<void> _pump(WidgetTester tester, {double pixelRatio = 1}) {
  return pumpBoardColumns(
    tester,
    testBoard([
      for (final status in TaskStatus.values)
        (status: status, tasks: tasksInARow(status, 10, name: status.code)),
    ]),
    physicalSize: const Size(980, 500) * pixelRatio,
    pixelRatio: pixelRatio,
  );
}

ScrollableState _columnOf(WidgetTester tester, String id) {
  return Scrollable.of(tester.element(cardPart(id)));
}

ScrollPosition _board(WidgetTester tester) {
  return Scrollable.of(_columnOf(tester, 'todo0').context).position;
}

void _reveal(WidgetTester tester, String id, {Duration duration = _time}) {
  unawaited(scrollToShow(tester.element(cardPart(id)), duration: duration));
}

/// What is seen of the cards of the column of [id].
Rect _listOf(WidgetTester tester, String id) {
  return tester.getRect(find.byWidget(_columnOf(tester, id).widget));
}

void main() {
  testWidgets('a card below goes to the foot of its column, and only there, in '
      'the time that was given', (tester) async {
    await _pump(tester);
    final column = _columnOf(tester, 'todo7').position;
    final out =
        tester.getRect(cardPart('todo7')).bottom -
        _listOf(tester, 'todo7').bottom;

    _reveal(tester, 'todo7');
    await tester.pump();
    await tester.pump(_time * 0.5);
    expect(column.pixels, closeTo(out * _follow.transform(0.5), 0.01));
    await tester.pump(_time * 0.5);

    expect(
      tester.getRect(cardPart('todo7')).bottom,
      _listOf(tester, 'todo7').bottom,
    );
    expect(_columnOf(tester, 'late0').position.pixels, 0);
    expect(_board(tester).pixels, 0);
    await tester.pump(const Duration(milliseconds: 1));
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('a card above goes to the top of its column', (tester) async {
    await _pump(tester);
    final column = _columnOf(tester, 'todo2').position;
    column.jumpTo(column.maxScrollExtent);
    await tester.pump();

    _reveal(tester, 'todo2');
    await tester.pumpAndSettle();

    expect(tester.getRect(cardPart('todo2')).top, _listOf(tester, 'todo2').top);
  });

  testWidgets('a card in a column out of sight brings the board sideways too', (
    tester,
  ) async {
    await _pump(tester);
    expect(tester.getRect(cardPart('done9')).right, greaterThan(980));

    _reveal(tester, 'done9');
    await tester.pumpAndSettle();

    final card = tester.getRect(cardPart('done9'));
    expect(card.right, 980);
    expect(card.bottom, lessThanOrEqualTo(_listOf(tester, 'done9').bottom));

    _reveal(tester, 'late0');
    await tester.pumpAndSettle();
    expect(tester.getRect(cardPart('late0')).left, 0);
  });

  testWidgets('a card in sight moves nothing, and stops what was scrolling', (
    tester,
  ) async {
    await _pump(tester);
    final column = _columnOf(tester, 'todo1').position;
    _reveal(tester, 'todo9');
    await tester.pump();
    await tester.pump(_time * 0.1);
    final reached = column.pixels;
    expect(reached, greaterThan(0));

    _reveal(tester, 'todo3');
    await tester.pumpAndSettle();

    expect(column.pixels, closeTo(reached, 0.5));
    expect(column.pixels, column.pixels.roundToDouble());
  });

  testWidgets('without time to take, it is there in the next frame', (
    tester,
  ) async {
    await _pump(tester);

    _reveal(tester, 'todo7', duration: Duration.zero);
    await tester.pump();

    expect(
      tester.getRect(cardPart('todo7')).bottom,
      _listOf(tester, 'todo7').bottom,
    );
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('of a card longer than its column, the start is seen', (
    tester,
  ) async {
    await pumpBoardColumns(
      tester,
      testBoard(
        [(status: TaskStatus.todo, tasks: tasksInARow(TaskStatus.todo, 3))],
        cardBuilder: (task, {required isNarrow}) {
          return SizedBox(key: ValueKey('card:${task.id}'), height: 700);
        },
      ),
      physicalSize: const Size(980, 500),
    );

    _reveal(tester, 'task1');
    await tester.pumpAndSettle();

    expect(tester.getRect(cardPart('task1')).top, _listOf(tester, 'task1').top);
  });

  testWidgets('it stops on a whole pixel at 125%', (tester) async {
    await _pump(tester, pixelRatio: 1.25);

    _reveal(tester, 'done8');
    await tester.pumpAndSettle();

    for (final position in [
      _columnOf(tester, 'done8').position,
      _board(tester),
    ]) {
      final physical = position.pixels * 1.25;
      expect(physical, greaterThan(0));
      expect(physical, closeTo(physical.roundToDouble(), 0.001));
    }
  });
}
