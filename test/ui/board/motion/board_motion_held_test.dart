import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/tasks/task_status.dart';
import 'package:terminasks/ui/board/layer/board_layer.dart';
import 'package:terminasks/ui/board/layer/open_layer_provider.dart';
import 'package:terminasks/ui/board/layer/task_form_target.dart';

import '../../../support/motion/change_board.dart';
import '../../../support/motion/moving_card.dart';
import '../../../support/pump/pump_cards.dart';
import '../../../support/pump/pump_day.dart';
import '../../../support/pump/pump_layers.dart';
import '../../../support/tasks/sample_task.dart';
import '../../../support/tasks/tasks_in_a_row.dart';

const Duration _instant = Duration(milliseconds: 1);
const Duration _exit = Duration(milliseconds: 200);
const Duration _formOut = Duration(milliseconds: 170);
const Duration _whole = Duration(seconds: 1);

/// The app with four cards under way and the form open over them.
Future<ProviderContainer> _pumpWithForm(WidgetTester tester) async {
  final container = await pumpDay(
    tester,
    tasks: tasksInARow(TaskStatus.doing, 4),
  );
  container
      .read(openLayerProvider.notifier)
      .open(const TaskFormLayer(NewTaskTarget()));
  await tester.pump();
  return container;
}

/// Where the cards of the four tasks are seen.
List<Rect> _cards(WidgetTester tester) {
  return [
    for (var card = 0; card < 4; card++) tester.getRect(cardPart('task$card')),
  ];
}

void main() {
  testWidgets('with the form open nothing changes on the board, and once it '
      'closes all of it moves together', (tester) async {
    final container = await _pumpWithForm(tester);
    final before = _cards(tester);
    final last = tasksInARow(TaskStatus.doing, 4).last;

    await changeBoard(tester, container, (tasks) => tasks.delete('task0'));
    await tester.pump(_whole);
    await changeBoard(
      tester,
      container,
      (tasks) => tasks.add(
        sampleTask(id: 'new').copyWith(status: TaskStatus.doing, position: 9),
      ),
    );
    await changeBoard(
      tester,
      container,
      (tasks) => tasks.save(last.copyWith(position: 0.5)),
    );
    await tester.pump(_whole);
    expect(_cards(tester), before);
    expect(opacityOf(tester, 'task0'), 1);
    expect(cardPart('new'), findsNothing);
    expect(tester.hasRunningAnimations, isFalse);

    container.read(openLayerProvider.notifier).close();
    await tester.pump();
    expect(_cards(tester), before);
    expect(slotOf(tester, 'task3'), before[1]);
    await tester.pump(_exit * 0.5);
    expect(opacityOf(tester, 'task0'), inExclusiveRange(0, 1));
    expect(topOf(tester, 'task3'), lessThan(before[3].top - 50));
    expect(topOf(tester, 'task1'), greaterThan(before[1].top + 50));
    expect(opacityOf(tester, 'new'), 0);

    await tester.pump(_whole);
    await tester.pump(_whole);
    expect(
      [
        for (final id in ['task3', 'task1', 'task2', 'new']) topOf(tester, id),
      ],
      [for (final card in before) card.top],
    );
    expect(cardPart('task0'), findsNothing);
    expect(opacityOf(tester, 'new'), 1);
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('the form that closes with nothing new moves nothing', (
    tester,
  ) async {
    final container = await _pumpWithForm(tester);
    await tester.pump(_whole);
    final before = _cards(tester);

    container.read(openLayerProvider.notifier).close();
    await tester.pump();
    await tester.pump();
    await tester.pump(_formOut * 0.5);

    expect(formBox, findsOneWidget);
    expect(_cards(tester), before);
    expect([
      for (var card = 0; card < 4; card++) opacityOf(tester, 'task$card'),
    ], everyElement(1));
  });

  testWidgets('a card that was leaving when the form opened goes away, and the '
      'others close its room', (tester) async {
    final container = await pumpDay(
      tester,
      tasks: tasksInARow(TaskStatus.doing, 2),
    );
    final top = topOf(tester, 'task0');
    await changeBoard(tester, container, (tasks) => tasks.delete('task0'));

    container
        .read(openLayerProvider.notifier)
        .open(const TaskFormLayer(NewTaskTarget()));
    await tester.pump(_exit + _instant);
    expect(cardPart('task0'), findsNothing);
    await tester.pump(_whole);

    expect(topOf(tester, 'task1'), top);
  });
}
