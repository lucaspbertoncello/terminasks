import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/tasks/task.dart';
import 'package:terminasks/domain/tasks/task_status.dart';
import 'package:terminasks/ui/board/focus/card_focus_provider.dart';
import 'package:terminasks/ui/board/selection/selected_task_provider.dart';

import '../support/cursor/ringed_item.dart';
import '../support/input/has_focus.dart';
import '../support/input/is_with_frame.dart';
import '../support/input/press_character.dart';
import '../support/input/press_tab.dart';
import '../support/platform/on_windows.dart';
import '../support/pump/pump_agenda_day.dart';
import '../support/pump/pump_layers.dart';
import '../support/tasks/agenda_tasks.dart';

final Day _tuesday = Day(2026, 12, 22);

const List<LogicalKeyboardKey> _arrows = [
  LogicalKeyboardKey.arrowDown,
  LogicalKeyboardKey.arrowUp,
  LogicalKeyboardKey.arrowLeft,
  LogicalKeyboardKey.arrowRight,
];

/// A done task and an open one on Tuesday, none on Wednesday and three today,
/// with one more of any time.
final List<Task> _tasks = [
  timedTask(
    'past1',
    start: 9,
    end: 10,
    day: _tuesday,
  ).copyWith(status: TaskStatus.done),
  timedTask(
    'past2',
    start: 14,
    end: 15,
    day: _tuesday,
  ).copyWith(status: TaskStatus.done),
  timedTask('a', start: 9, end: 10),
  timedTask('b', start: 11, end: 12),
  timedTask('c', start: 15, end: 16),
  anyTimeTask('any'),
];

/// Selects the task [id] with the focus on it, as a walk leaves it.
Future<void> _startAt(WidgetTester tester, String id) async {
  final container = tester.container();
  container.read(selectedTaskProvider.notifier).select(id);
  container.read(cardFocusProvider(id)).requestQuietly();
  await tester.pump();
}

void main() {
  for (final (name, press, from, to)
      in <(String, Future<void> Function(WidgetTester), String, String)>[
        ('j', (tester) => pressCharacter(tester, 'j'), 'a', 'b'),
        ('k', (tester) => pressCharacter(tester, 'k'), 'b', 'a'),
        ('g', (tester) => pressCharacter(tester, 'g'), 'c', 'a'),
        ('G', (tester) => pressCharacter(tester, 'G'), 'a', 'c'),
        // Over a day that is over, a plate is a stop as any other.
        ('h', (tester) => pressCharacter(tester, 'h'), 'c', 'past2'),
        ('l', (tester) => pressCharacter(tester, 'l'), 'past1', 'a'),
        ('down', (tester) => tester.sendKeyEvent(_arrows[0]), 'a', 'b'),
        ('up', (tester) => tester.sendKeyEvent(_arrows[1]), 'b', 'a'),
        ('left', (tester) => tester.sendKeyEvent(_arrows[2]), 'a', 'past1'),
        ('right', (tester) => tester.sendKeyEvent(_arrows[3]), 'past2', 'c'),
      ]) {
    testWidgets('$name goes from $from to $to, which gets the focus and the '
        'ring', (tester) async {
      final container = await pumpAgendaDay(tester, tasks: _tasks);
      await _startAt(tester, from);

      await press(tester);
      await tester.pump();

      expect(container.read(selectedTaskProvider), to);
      expect(hasFocus(tester, agendaBlock(to)), isTrue);
      expect(await isRinged(tester, agendaBlock(to)), isTrue);
      expect(await isRinged(tester, agendaBlock(from)), isFalse);
    }, variant: onWindows);
  }

  testWidgets('without a block that is selected, any key goes to the first one '
      'of the week', (tester) async {
    final container = await pumpAgendaDay(tester, tasks: _tasks);

    for (final start in [null, 'any']) {
      for (final character in ['h', 'j', 'k', 'l', 'g', 'G']) {
        final selection = container.read(selectedTaskProvider.notifier);
        start == null ? selection.clear() : selection.select(start);

        await pressCharacter(tester, character);
        await tester.pump();

        expect(container.read(selectedTaskProvider), 'past1');
        expect(hasFocus(tester, agendaBlock('past1')), isTrue);
      }
    }
  }, variant: onWindows);

  testWidgets('with nowhere to go, the keys are still of the agenda, and '
      'nothing changes', (tester) async {
    final container = await pumpAgendaDay(
      tester,
      tasks: [timedTask('noon', start: 12, end: 13)],
      physicalSize: const Size(980, 640),
    );
    Future<void> pressAll() async {
      for (final key in _arrows) {
        expect(await tester.sendKeyEvent(key), isTrue);
      }
      for (final character in ['h', 'j', 'k', 'l', 'g', 'G']) {
        expect(await pressCharacter(tester, character), isTrue);
      }
      await settleLayer(tester);
    }

    await _startAt(tester, 'noon');
    agendaScroll(tester).jumpTo(0);
    await pressAll();
    expect(container.read(selectedTaskProvider), 'noon');
    expect(hasFocus(tester, agendaBlock('noon')), isTrue);
    expect(agendaScroll(tester).pixels, 0);

    container.read(selectedTaskProvider.notifier).clear();
    await openInAgenda(tester, Day(2026, 12, 31));
    await pressAll();
    expect(container.read(selectedTaskProvider), isNull);
    expect(isWithFrame(), isTrue);
  }, variant: onWindows);

  testWidgets('from the box of a block, j goes to the block below', (
    tester,
  ) async {
    await pumpAgendaDay(tester, tasks: _tasks);
    await _startAt(tester, 'a');
    await pressTab(tester);
    expect(hasFocus(tester, agendaBlock('a')), isTrue);
    expect(
      FocusManager.instance.primaryFocus,
      isNot(tester.container().read(cardFocusProvider('a'))),
    );

    await pressCharacter(tester, 'j');
    await tester.pump();

    expect(
      FocusManager.instance.primaryFocus,
      tester.container().read(cardFocusProvider('b')),
    );
  }, variant: onWindows);

  testWidgets('back on the board, the keys walk over its cards again', (
    tester,
  ) async {
    final container = await pumpAgendaDay(tester, tasks: _tasks);
    await pressCharacter(tester, 'j');
    expect(container.read(selectedTaskProvider), 'past1');

    await pressCharacter(tester, 'v');
    await settleLayer(tester);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await pressCharacter(tester, 'j');

    expect(container.read(selectedTaskProvider), isIn(['a', 'b', 'c', 'any']));
  }, variant: onWindows);
}
