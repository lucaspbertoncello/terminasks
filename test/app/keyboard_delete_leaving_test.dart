import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/tasks/task_status.dart';
import 'package:terminasks/ui/board/layer/open_layer_provider.dart';
import 'package:terminasks/ui/board/selection/selected_task_provider.dart';

import '../support/cursor/drawn_cursor.dart';
import '../support/cursor/framed_card.dart';
import '../support/input/has_focus.dart';
import '../support/input/press_character.dart';
import '../support/motion/reduce_motion.dart';
import '../support/platform/on_windows.dart';
import '../support/pump/pump_cards.dart';
import '../support/pump/pump_columns.dart';
import '../support/pump/pump_day.dart';
import '../support/pump/pump_deletion.dart';
import '../support/pump/pump_layers.dart';
import '../support/tasks/tasks_in_a_row.dart';

/// A part of the time the card takes to go away.
const Duration _onTheWay = Duration(milliseconds: 50);

String? _selected(WidgetTester tester) {
  return tester.container().read(selectedTaskProvider);
}

Finder _underWay(String id) {
  return find.descendant(
    of: columnOf(TaskStatus.doing),
    matching: cardPart(id),
  );
}

Future<void> _delete(WidgetTester tester) async {
  await pressCharacter(tester, 's');
  await waitForDatabase(tester);
}

void main() {
  testWidgets('while the card leaves, nothing acts on a task', (tester) async {
    await askToDelete(tester, 'task1');
    await _delete(tester);
    await tester.pump(_onTheWay);

    for (final character in ['x', 'e', 'd', 'L', 'H']) {
      await pressCharacter(tester, character);
    }
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await waitForDatabase(tester);

    expect(cardPart('task1'), findsOneWidget);
    expect(tester.container().read(openLayerProvider), isNull);
    expect(_underWay('task0'), findsOneWidget);
    expect(_underWay('task2'), findsOneWidget);
  }, variant: onWindows);

  testWidgets('who walks while the card leaves goes on from the one that takes '
      'its place, and stays there', (tester) async {
    await askToDelete(tester, 'task0');
    final leaving = drawnCursor(tester)!.border;
    await _delete(tester);
    await tester.pump(_onTheWay);
    expect(drawnCursor(tester)!.border, leaving);

    await pressCharacter(tester, 'j');
    await settleLayer(tester);
    await settleLayer(tester);

    expect(cardPart('task0'), findsNothing);
    expect(_selected(tester), 'task2');
    expect(hasFocus(tester, cardPart('task2')), isTrue);
    expect(await isFramed(tester, 'task2'), isTrue);
  }, variant: onWindows);

  testWidgets('the card that is gone first does not end the wait of the next '
      'one', (tester) async {
    final container = await pumpDay(
      tester,
      tasks: tasksInARow(TaskStatus.todo, 5),
    );
    container.read(selectedTaskProvider.notifier).select('task0');
    await tester.pump();
    await pressCharacter(tester, 'd');
    await _delete(tester);
    await tester.pump(_onTheWay);
    await pressCharacter(tester, 'j');
    await pressCharacter(tester, 'd');
    await _delete(tester);
    await tester.pump(const Duration(milliseconds: 160));
    await waitForDatabase(tester);
    expect(cardPart('task0'), findsNothing);
    expect(cardPart('task2'), findsOneWidget);

    await pressCharacter(tester, 'j');

    expect(_selected(tester), 'task4');
  }, variant: onWindows);

  testWidgets('with motion reduced the cursor is on the next card at once', (
    tester,
  ) async {
    reduceMotion(tester);
    await askToDelete(tester, 'task1');

    await _delete(tester);

    expect(cardPart('task1'), findsNothing);
    expect(_selected(tester), 'task2');
    expect(await isFramed(tester, 'task2'), isTrue);
  }, variant: onWindows);
}
