import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/domain/tasks/task_status.dart';
import 'package:terminasks/ui/board/focus/card_focus_provider.dart';
import 'package:terminasks/ui/board/selection/selected_task_provider.dart';
import 'package:terminasks/ui/tone/tone_provider.dart';

import '../../../support/cursor/drawn_cursor.dart';
import '../../../support/cursor/framed_card.dart';
import '../../../support/input/press_tone_key.dart';
import '../../../support/motion/change_board.dart';
import '../../../support/motion/moving_card.dart';
import '../../../support/pump/pump_day.dart';
import '../../../support/tasks/tasks_in_a_row.dart';

const Duration _instant = Duration(milliseconds: 1);
const Duration _exit = Duration(milliseconds: 200);
const Duration _room = Duration(milliseconds: 320);
const Duration _slide = Duration(milliseconds: 200);

void main() {
  testWidgets('a click on the part of a sliding card that is out of its place '
      'is on that card', (tester) async {
    final container = await pumpDay(
      tester,
      tasks: tasksInARow(TaskStatus.doing, 4),
    );
    await changeBoard(tester, container, (tasks) => tasks.delete('task0'));
    await tester.pump(_exit + _instant);
    await tester.pump(_room * 0.05);
    final (seen, slot) = (shownOf(tester, 'task1'), slotOf(tester, 'task1'));
    final at = seen.bottomCenter.translate(0, -5);
    expect(at.dy, greaterThan(slot.bottom + 10));

    await tester.tapAt(at, kind: PointerDeviceKind.mouse);
    await tester.pump();

    expect(container.read(selectedTaskProvider), 'task1');
    await tester.pump(_room);
  });

  testWidgets('a card that is leaving takes no click', (tester) async {
    final container = await pumpDay(
      tester,
      tasks: tasksInARow(TaskStatus.doing, 2),
    );
    await changeBoard(tester, container, (tasks) => tasks.delete('task0'));

    await tester.tapAt(
      slotOf(tester, 'task0').center,
      kind: PointerDeviceKind.mouse,
    );
    await tester.pump();

    expect(container.read(selectedTaskProvider), isNull);
  });

  testWidgets('the focus of a card that leaves goes to no other card, and the '
      'keys of the app still work', (tester) async {
    final container = await pumpDay(
      tester,
      tasks: tasksInARow(TaskStatus.doing, 3),
    );
    for (final id in ['task1', 'task0']) {
      container.read(cardFocusProvider(id)).requestFocus();
      await tester.pump();
      expect(container.read(selectedTaskProvider), id);
    }

    await changeBoard(tester, container, (tasks) => tasks.delete('task0'));
    expect(container.read(selectedTaskProvider), 'task0');
    expect(container.read(cardFocusProvider('task1')).hasFocus, isFalse);
    expect(await pressToneKey(tester), isTrue);
    expect(container.read(toneProvider), Tone.light);
    await tester.pump(_exit + _instant);
    await tester.pump(_room);

    expect(container.read(selectedTaskProvider), 'task0');
    expect(container.read(cardFocusProvider('task1')).hasFocus, isFalse);
    await tester.pump(const Duration(seconds: 3));
  });

  testWidgets('the cursor goes to the new place of its card without waiting '
      'for it', (tester) async {
    final container = await pumpDay(
      tester,
      tasks: tasksInARow(TaskStatus.doing, 3),
    );
    container.read(selectedTaskProvider.notifier).select('task2');
    await tester.pump();
    await changeBoard(tester, container, (tasks) => tasks.delete('task0'));

    await tester.pump(_exit + _instant);
    await tester.pump();
    await tester.pump(_slide);

    final slot = slotOf(tester, 'task2');
    expect(topOf(tester, 'task2'), greaterThan(slot.top + 0.5));
    expect(drawnCursor(tester)?.border, slot.inflate(cursorGap));
    await tester.pump(_room);
    expect(await isFramed(tester, 'task2'), isTrue);
  });

  testWidgets('the cursor goes away once its card is gone', (tester) async {
    final container = await pumpDay(
      tester,
      tasks: tasksInARow(TaskStatus.doing, 2),
    );
    container.read(selectedTaskProvider.notifier).select('task0');
    await tester.pump();
    final border = drawnCursor(tester)!.border;

    await changeBoard(tester, container, (tasks) => tasks.delete('task0'));
    await tester.pump(_exit);
    expect(drawnCursor(tester)?.border, border);
    expect(drawnCursor(tester)?.opacity, 1);
    await tester.pump(_instant);
    await tester.pump();
    await tester.pump(_slide);

    expect(drawnCursor(tester)?.opacity, 0);
  });
}
