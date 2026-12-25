import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/tasks/task_status.dart';
import 'package:terminasks/ui/board/selection/selected_task_provider.dart';

import '../../../support/cursor/drawn_cursor.dart';
import '../../../support/cursor/framed_card.dart';
import '../../../support/pump/pump_cards.dart';
import '../../../support/pump/pump_day.dart';
import '../../../support/tasks/tasks_in_a_row.dart';

const Duration _slide = Duration(milliseconds: 200);
const Duration _fade = Duration(milliseconds: 160);

/// The app with 30 cards in the column of what is to do and one in each of the
/// others, with the cursor around [selected].
Future<ProviderContainer> _pump(
  WidgetTester tester, {
  required String selected,
  Size physicalSize = const Size(1920, 1080),
}) async {
  final container = await pumpDay(
    tester,
    physicalSize: physicalSize,
    tasks: [
      ...tasksInARow(TaskStatus.todo, 30),
      ...tasksInARow(TaskStatus.late, 1, name: 'late'),
      ...tasksInARow(TaskStatus.doing, 1, name: 'doing'),
      ...tasksInARow(TaskStatus.done, 1, name: 'done'),
    ],
  );
  container.read(selectedTaskProvider.notifier).select(selected);
  await tester.pump();
  return container;
}

ScrollPosition _columnOf(WidgetTester tester, String id) {
  return Scrollable.of(tester.element(cardPart(id))).position;
}

ScrollPosition _boardOf(WidgetTester tester, String id) {
  final column = Scrollable.of(tester.element(cardPart(id)));
  return Scrollable.of(column.context).position;
}

/// What is seen of the cards of the column of what is to do.
Rect _listOf(WidgetTester tester) {
  final column = Scrollable.of(tester.element(cardPart('task0')));
  return tester.getRect(find.byWidget(column.widget));
}

void main() {
  testWidgets('a column that scrolls takes it along in the same frame', (
    tester,
  ) async {
    await _pump(tester, selected: 'task3');
    final before = tester.getTopLeft(cardPart('task3')).dy;

    _columnOf(tester, 'task3').jumpTo(40);
    await tester.pump();

    expect(tester.getTopLeft(cardPart('task3')).dy, before - 40);
    expect(await isFramed(tester, 'task3'), isTrue);
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('it goes along with a column that scrolls during the slide', (
    tester,
  ) async {
    final container = await _pump(tester, selected: 'task2');
    container.read(selectedTaskProvider.notifier).select('task3');
    await tester.pump();
    await tester.pump();
    await tester.pump(_slide * 0.25);
    final before = drawnCursor(tester)!.border;

    _columnOf(tester, 'task3').jumpTo(40);
    await tester.pump();

    expect(
      drawnCursor(tester)!.border,
      rectMoreOrLessEquals(before.translate(0, -40)),
    );
    await tester.pump(_slide);
    expect(await isFramed(tester, 'task3'), isTrue);
  });

  testWidgets('a board that scrolls takes it along in the same frame', (
    tester,
  ) async {
    await _pump(tester, selected: 'doing0', physicalSize: const Size(980, 640));
    final before = tester.getTopLeft(cardPart('doing0')).dx;

    _boardOf(tester, 'doing0').jumpTo(50);
    await tester.pump();

    expect(tester.getTopLeft(cardPart('doing0')).dx, before - 50);
    expect(await isFramed(tester, 'doing0'), isTrue);
  });

  for (final (name, size) in const [
    ('narrower', Size(1500, 1080)),
    ('lower', Size(1920, 900)),
  ]) {
    testWidgets('a $name window has it around the card in the same frame', (
      tester,
    ) async {
      await _pump(tester, selected: 'done0');

      tester.view.physicalSize = size;
      await tester.pump();

      expect(await isFramed(tester, 'done0'), isTrue);
      await tester.pump(_slide * 0.25);
      expect(await isFramed(tester, 'done0'), isTrue);
    });
  }

  for (final (name, id) in [('top', 'task3'), ('foot', 'task12')]) {
    testWidgets('it is seen with 6 px of the card out of the column at the '
        '$name, and goes away with 7', (tester) async {
      await _pump(tester, selected: id);
      final column = _columnOf(tester, id);

      /// Leaves [out] px of the card out of what is seen.
      Future<void> cut(double out) async {
        final (card, list) = (tester.getRect(cardPart(id)), _listOf(tester));
        final move = name == 'top'
            ? card.top - list.top + out
            : card.bottom - list.bottom - out;
        column.jumpTo(column.pixels + move);
        await tester.pump();
      }

      for (final out in [5.0, 6.0]) {
        await cut(out);
        expect(await isFramed(tester, id), isTrue, reason: '$out px out');
      }

      await cut(7);
      await tester.pump();
      await tester.pump(_fade);
      expect(drawnCursor(tester)?.opacity, 0);

      await cut(5);
      expect(await isFramed(tester, id), isTrue);
    });
  }
}
