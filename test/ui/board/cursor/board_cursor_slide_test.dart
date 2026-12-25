import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/tasks/tasks_repository_provider.dart';
import 'package:terminasks/domain/tasks/task_status.dart';
import 'package:terminasks/ui/board/actions/task_actions_provider.dart';
import 'package:terminasks/ui/board/selection/selected_task_provider.dart';

import '../../../support/cursor/drawn_cursor.dart';
import '../../../support/cursor/framed_card.dart';
import '../../../support/pump/pump_cursor.dart';
import '../../../support/pump/pump_day.dart';
import '../../../support/tasks/draft_of.dart';
import '../../../support/tasks/sample_task.dart';

const Duration _slide = Duration(milliseconds: 200);
const Duration _makeRoom = Duration(milliseconds: 320);

const Curve _follow = Cubic(0.2, 0.8, 0.2, 1);

/// Expects the cursor to be drawn whole [way] of the way from [from] to [to].
void _expectOnTheWay(WidgetTester tester, Rect from, Rect to, double way) {
  final (:border, :opacity, corner: _, ring: _) = drawnCursor(tester)!;
  final place = Rect.lerp(from, to, _follow.transform(way))!;
  expect(border, rectMoreOrLessEquals(place, epsilon: 0.01));
  expect(opacity, 1);
}

/// Shows the cursor around `task1`, with cards 80 px high, and gives the height
/// of the card [id], to be changed.
Future<ValueNotifier<double>> _pumpHeightOf(
  WidgetTester tester,
  String id,
) async {
  final height = ValueNotifier<double>(80);
  addTearDown(height.dispose);
  await pumpCursorAlone(
    tester,
    selected: 'task1',
    cardBuilder: (task) => ValueListenableBuilder(
      valueListenable: height,
      builder: (_, height, _) => SizedBox(
        key: ValueKey('card:${task.id}'),
        height: task.id == id ? height : 80,
      ),
    ),
  );
  return height;
}

void main() {
  testWidgets('with no task selected there is no cursor', (tester) async {
    await pumpCursor(tester);

    expect(drawnCursor(tester), isNull);
  });

  testWidgets('it appears whole and in its place, in the first frame', (
    tester,
  ) async {
    await pumpCursor(tester, selected: 'task1');

    expect(await isFramed(tester, 'task1'), isTrue);
    expect(drawnCursor(tester)?.opacity, 1);
    expect(tester.hasRunningAnimations, isFalse);
  });

  for (final next in ['task2', 'done0']) {
    testWidgets('it slides to $next in 200 ms', (tester) async {
      final container = await pumpCursor(tester, selected: 'task0');
      final (from, to) = (
        borderAround(tester, 'task0'),
        borderAround(tester, next),
      );

      container.read(selectedTaskProvider.notifier).select(next);
      await tester.pump();
      expect(await isFramed(tester, 'task0'), isTrue);
      await tester.pump();
      for (final way in [0.25, 0.5, 0.75]) {
        await tester.pump(_slide * 0.25);
        _expectOnTheWay(tester, from, to, way);
        expect(await isFramed(tester, 'task0'), isFalse);
      }
      await tester.pump(_slide * 0.25);

      expect(await isFramed(tester, next), isTrue);
      await tester.pump(const Duration(milliseconds: 1));
      expect(tester.hasRunningAnimations, isFalse);

      // The first instant of another slide is still in the old place.
      container.read(selectedTaskProvider.notifier).select('task0');
      await tester.pump();
      expect(await isFramed(tester, next), isTrue);
    });
  }

  testWidgets('a new slide starts from where the cursor is seen', (
    tester,
  ) async {
    final container = await pumpCursor(tester, selected: 'task0');
    final selection = container.read(selectedTaskProvider.notifier);
    selection.select('task2');
    await tester.pump();
    await tester.pump();
    await tester.pump(_slide * 0.25);
    final seen = drawnCursor(tester)!.border;

    selection.select('done0');
    await tester.pump();
    _expectOnTheWay(tester, seen, seen, 0);
    await tester.pump();
    await tester.pump(_slide * 0.5);

    _expectOnTheWay(tester, seen, borderAround(tester, 'done0'), 0.5);
    await tester.pump(_slide);
    expect(await isFramed(tester, 'done0'), isTrue);
  });

  testWidgets('it slides when the card above grows a line', (tester) async {
    final container = await pumpCursor(tester, selected: 'task1');
    final from = borderAround(tester, 'task1');

    final edit = container
        .read(taskActionsProvider)
        .edit('task0', draftOf(sampleTask(), description: 'Só as da varanda.'));
    await waitForDatabase(tester);
    await edit;
    final to = borderAround(tester, 'task1');
    expect(to.top, greaterThan(from.top + 10));
    await tester.pump(_slide * 0.5);

    _expectOnTheWay(tester, from, to, 0.5);
    await tester.pump(_slide * 0.5);
    expect(await isFramed(tester, 'task1'), isTrue);
  });

  testWidgets('it slides when only the card above changes, as when the text of '
      'its deadline takes another line', (tester) async {
    final height = await _pumpHeightOf(tester, 'task0');
    final from = borderAround(tester, 'task1');

    height.value = 100;
    await tester.pump();
    expect(borderAround(tester, 'task1'), from.translate(0, 20));
    await tester.pump();
    await tester.pump(_slide);

    expect(await isFramed(tester, 'task1'), isTrue);
  });

  testWidgets('it takes the new size of its card in 200 ms, when the card '
      'grows in its place', (tester) async {
    final height = await _pumpHeightOf(tester, 'task1');
    final from = borderAround(tester, 'task1');

    height.value = 120;
    await tester.pump();
    final to = borderAround(tester, 'task1');
    expect(to.topLeft, from.topLeft);
    expect(to.height, from.height + 40);
    _expectOnTheWay(tester, from, to, 0);
    await tester.pump();
    await tester.pump(_slide * 0.5);

    _expectOnTheWay(tester, from, to, 0.5);
    await tester.pump(_slide * 0.5);
    expect(await isFramed(tester, 'task1'), isTrue);
  });

  testWidgets('it slides when a task comes in at the top of the column', (
    tester,
  ) async {
    final container = await pumpCursor(tester, selected: 'task0');
    final from = borderAround(tester, 'task0');

    final add = container
        .read(tasksRepositoryProvider)
        .add(
          sampleTask(id: 'new')
              .copyWith(status: TaskStatus.doing, position: -1),
        );
    await waitForDatabase(tester);
    await add;
    final to = borderAround(tester, 'task0');
    expect(to.top, greaterThan(from.top + 80));
    await tester.pump(_slide * 0.5);

    _expectOnTheWay(tester, from, to, 0.5);
    await tester.pump(_slide * 0.5);
    _expectOnTheWay(tester, from, to, 1);
    // The card itself takes longer to get there.
    await tester.pump(_makeRoom - _slide);
    expect(await isFramed(tester, 'task0'), isTrue);
  });
}
