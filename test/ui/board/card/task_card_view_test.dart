import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/tasks/task_status.dart';
import 'package:terminasks/ui/board/card/task_card.dart';
import 'package:terminasks/ui/board/categories/categories_provider.dart';
import 'package:terminasks/ui/board/filters/search_focus_provider.dart';
import 'package:terminasks/ui/board/layer/board_layer.dart';
import 'package:terminasks/ui/board/layer/open_layer_provider.dart';
import 'package:terminasks/ui/board/layer/task_form_target.dart';
import 'package:terminasks/ui/board/selection/selected_task_provider.dart';

import '../../../support/input/click_on.dart';
import '../../../support/input/has_focus.dart';
import '../../../support/look/today_scene.dart';
import '../../../support/motion/flying_cards.dart';
import '../../../support/platform/on_windows.dart';
import '../../../support/pump/pump_cards.dart';
import '../../../support/pump/pump_columns.dart';
import '../../../support/pump/pump_day.dart';
import '../../../support/tasks/sample_task.dart';

/// The card of the task [id] in the column of [status].
Finder _cardIn(TaskStatus status, String id) {
  return find.descendant(of: columnOf(status), matching: cardPart(id));
}

void main() {
  testWidgets('the box completes the task, and reopens it', (tester) async {
    await pumpDay(tester, tasks: [sampleTask()]);

    await clickOn(tester, cardPart('t1', 'box'));
    await waitForDatabase(tester);
    expect(_cardIn(TaskStatus.done, 't1'), findsOneWidget);
    await tester.pump(wholeFlight);

    await clickOn(tester, cardPart('t1', 'box'));
    await waitForDatabase(tester);
    expect(_cardIn(TaskStatus.todo, 't1'), findsOneWidget);
  });

  testWidgets('the button takes the task to the next column, until the last', (
    tester,
  ) async {
    await pumpDay(tester, tasks: [sampleTask()]);

    await clickOn(tester, cardPart('t1', 'move'));
    await waitForDatabase(tester);
    expect(_cardIn(TaskStatus.doing, 't1'), findsOneWidget);
    await tester.pump(wholeFlight);

    await clickOn(tester, cardPart('t1', 'move'));
    await waitForDatabase(tester);
    expect(_cardIn(TaskStatus.done, 't1'), findsOneWidget);
    expect(cardPart('t1', 'move'), findsNothing);
  });

  testWidgets('one click selects the card, and two open its form', (
    tester,
  ) async {
    final container = await pumpDay(
      tester,
      tasks: [
        sampleTask(),
        sampleTask(id: 't2').copyWith(position: 1),
      ],
    );
    expect(container.read(selectedTaskProvider), isNull);

    await clickOn(tester, cardPart('t2', 'title'));
    await tester.pump();
    expect(container.read(selectedTaskProvider), 't2');
    expect(hasFocus(tester, cardPart('t2')), isTrue);
    expect(container.read(openLayerProvider), isNull);

    await clickOn(tester, cardPart('t2', 'title'));
    await tester.pump();
    expect(
      container.read(openLayerProvider),
      isA<TaskFormLayer>().having(
        (form) => form.target,
        'target',
        const TaskTarget('t2'),
      ),
    );
  });

  testWidgets('a click takes the focus from the search to the card', (
    tester,
  ) async {
    final container = await pumpDay(tester, tasks: [sampleTask()]);
    container.read(searchFocusProvider).requestFocus();
    await tester.pump();
    expect(container.read(searchFocusProvider).hasFocus, isTrue);

    await clickOn(tester, cardPart('t1', 'title'));
    await tester.pump();

    expect(hasFocus(tester, cardPart('t1')), isTrue);
    expect(container.read(selectedTaskProvider), 't1');
    // The time that a second click counts.
    await tester.pump(const Duration(seconds: 1));
  }, variant: onWindows);

  testWidgets('a card that went to another column and back still takes the '
      'focus', (tester) async {
    await pumpDay(tester, tasks: [sampleTask()]);

    for (var column = 0; column < 2; column++) {
      await clickOn(tester, cardPart('t1', 'box'));
      await waitForDatabase(tester);
      await clickOn(tester, cardPart('t1', 'title'));
      await tester.pump(const Duration(seconds: 1));

      expect(hasFocus(tester, cardPart('t1')), isTrue);
    }
  });

  testWidgets('a card keeps its state when the one above it leaves', (
    tester,
  ) async {
    await pumpDay(
      tester,
      tasks: [
        sampleTask(),
        sampleTask(id: 't2').copyWith(position: 1),
      ],
    );
    final second = find.ancestor(
      of: cardPart('t2'),
      matching: find.byType(TaskCard),
    );
    final state = tester.state(second);

    await clickOn(tester, cardPart('t1', 'box'));
    await waitForDatabase(tester);

    expect(_cardIn(TaskStatus.done, 't1'), findsOneWidget);
    expect(tester.state(second), same(state));
  });

  for (final (name, overrides, count) in [
    ('has the category of the task', <Override>[], 1),
    (
      'goes without a category that is gone',
      [categoriesProvider.overrideWith((_) => Stream.value(const []))],
      0,
    ),
  ]) {
    testWidgets(name, (tester) async {
      await pumpDay(
        tester,
        categories: todayScene().categories,
        tasks: [sampleTask().copyWith(categoryId: () => 'pes')],
        overrides: overrides,
      );

      expect(cardPart('t1'), findsOneWidget);
      expect(
        find.descendant(of: cardPart('t1'), matching: find.text('+pessoal')),
        findsNWidgets(count),
      );
    });
  }
}
