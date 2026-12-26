import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/tasks/task.dart';
import 'package:terminasks/domain/tasks/task_status.dart';
import 'package:terminasks/domain/views/app_view.dart';
import 'package:terminasks/ui/board/card/task_card.dart';
import 'package:terminasks/ui/board/card/task_card_view.dart';
import 'package:terminasks/ui/board/day/open_day_provider.dart';
import 'package:terminasks/ui/views/view_actions_provider.dart';

import '../support/fakes/slow_tasks_repository.dart';
import '../support/motion/moving_card.dart';
import '../support/motion/reduce_motion.dart';
import '../support/motion/trip_scene.dart';
import '../support/platform/on_windows.dart';
import '../support/platform/window_visibility.dart';
import '../support/pump/pump_agenda_day.dart';
import '../support/pump/pump_cards.dart';
import '../support/pump/pump_day.dart';
import '../support/tasks/tasks_in_a_row.dart';

const Duration _time = Duration(milliseconds: 380);
const Duration _last = Duration(milliseconds: 10);
const Duration _reading = Duration(milliseconds: 300);
const Curve _glide = Cubic(0.16, 1, 0.3, 1);

/// What each card waits: 34 ms for each column before its own, the hidden one
/// of the late ones too, and 26 for each card above it.
const Map<String, Duration> _waits = {
  'todo0': Duration(milliseconds: 34),
  'todo1': Duration(milliseconds: 34 + 26),
  'doing0': Duration(milliseconds: 2 * 34),
};

List<Task> _tasks() => [
  ...tasksInARow(TaskStatus.todo, 2, name: 'todo'),
  ...tasksInARow(TaskStatus.doing, 1, name: 'doing'),
];

Future<void> _showBoard(WidgetTester tester) {
  tester.container().read(viewActionsProvider).show(AppView.board);
  return tester.pump();
}

/// Shows the board, in place of the agenda, on a week with the three tasks that
/// takes [_reading] to come.
Future<void> _showUnreadWeek(WidgetTester tester) async {
  final delay = ReadingDelay();
  final container = await pumpAgendaDay(
    tester,
    tasks: [
      for (final task in _tasks())
        task.copyWith(day: anotherWeek, dueDay: anotherWeek),
    ],
    overrides: [slowTasksRepository(delay)],
  );
  delay.time = _reading;
  container.read(openDayProvider.notifier).open(anotherWeek);
  await _showBoard(tester);
  await waitForDatabase(tester);
}

/// Expects the card [id] to have done [way] of its way from the right.
void _expectOnTheWay(WidgetTester tester, String id, double way) {
  final seen = _glide.transform(way.clamp(0, 1));
  final shown = tester.getRect(cardPart(id));
  final slot = slotOf(tester, id);
  expect(shown.left, closeTo(slot.left + 22 * (1 - seen), 0.01), reason: id);
  expect(shown.top, slot.top, reason: id);
  expect(shown.size, slot.size, reason: id);
  expect(opacityOf(tester, id), closeTo(seen, 0.001), reason: id);
}

void _expectThere(WidgetTester tester, Iterable<String> ids) {
  for (final id in ids) {
    expect(tester.getRect(cardPart(id)), slotOf(tester, id), reason: id);
    expect(opacityOf(tester, id), 1, reason: id);
  }
}

void main() {
  testWidgets('the board that comes back brings each card from 22 px at the '
      'right, in 380 ms, one after the other', (tester) async {
    await pumpAgendaDay(tester, tasks: _tasks());

    await _showBoard(tester);

    expect(agendaPane, findsNothing);
    var gone = Duration.zero;
    void expectAll() {
      for (final MapEntry(key: id, value: wait) in _waits.entries) {
        final way = (gone - wait).inMicroseconds / _time.inMicroseconds;
        _expectOnTheWay(tester, id, way);
      }
    }

    expectAll();
    for (final wait in _waits.values) {
      for (final moment in [wait, wait + _time * 0.5]) {
        if (moment > gone) {
          await tester.pump(moment - gone);
          gone = moment;
          expectAll();
        }
      }
    }
    for (final wait in _waits.values) {
      final end = wait + _time;
      await tester.pump(end - _last - gone);
      gone = end - _last;
      expectAll();
    }
    await tester.pump(_last);
    _expectThere(tester, _waits.keys);
  }, variant: onWindows);

  testWidgets('no card is built again while the board comes in', (
    tester,
  ) async {
    await pumpAgendaDay(tester, tasks: _tasks());
    await _showBoard(tester);
    final built = <Type>{};
    debugOnRebuildDirtyWidget = (element, _) =>
        built.add(element.widget.runtimeType);
    addTearDown(() => debugOnRebuildDirtyWidget = null);

    for (var frame = 0; frame < 6; frame++) {
      await tester.pump(_time * 0.1);
    }
    debugOnRebuildDirtyWidget = null;

    expect(opacityOf(tester, 'todo0'), inExclusiveRange(0, 1));
    expect(built, contains(MatrixTransition));
    expect(built, isNot(contains(TaskCardView)));
    expect(built, isNot(contains(TaskCard)));
  }, variant: onWindows);

  testWidgets('the app that opens on the board has its cards in their places '
      'at once', (tester) async {
    await pumpDay(tester, tasks: _tasks());

    _expectThere(tester, _waits.keys);
  }, variant: onWindows);

  testWidgets('with motion reduced, the board is there in the next '
      'frame', (tester) async {
    reduceMotion(tester);
    await pumpAgendaDay(tester, tasks: _tasks());

    await _showBoard(tester);

    _expectThere(tester, _waits.keys);
  }, variant: onWindows);

  testWidgets('the cards of a week that is still to be read come in once it '
      'is, and only then', (tester) async {
    await _showUnreadWeek(tester);
    await tester.pump(_reading - const Duration(milliseconds: 1));
    expect(cardPart('todo0'), findsNothing);

    await tester.pump(const Duration(milliseconds: 1));
    await waitForDatabase(tester);
    _expectOnTheWay(tester, 'todo0', 0);
    await tester.pump(_waits['todo0']! + _time * 0.5);
    _expectOnTheWay(tester, 'todo0', 0.5);
    await tester.pump(_time);
    _expectThere(tester, _waits.keys);
  }, variant: onWindows);

  testWidgets('the cards of a week that is read with the window hidden are in '
      'their places when it is back', (tester) async {
    await _showUnreadWeek(tester);

    hideWindow(tester);
    await tester.pump(_reading);
    showWindow(tester);
    await waitForDatabase(tester);

    _expectThere(tester, _waits.keys);
  }, variant: onWindows);
}
