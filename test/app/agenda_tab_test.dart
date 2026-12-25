import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/agenda/agenda_size.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/tasks/task.dart';
import 'package:terminasks/domain/tasks/task_status.dart';
import 'package:terminasks/ui/agenda/initial_agenda_size_provider.dart';
import 'package:terminasks/ui/board/focus/card_focus_provider.dart';
import 'package:terminasks/ui/board/selection/selected_task_provider.dart';

import '../support/cursor/ringed_item.dart';
import '../support/input/focused_name.dart';
import '../support/input/press_tab.dart';
import '../support/input/press_with_shift.dart';
import '../support/input/turn_wheel.dart';
import '../support/platform/on_windows.dart';
import '../support/pump/pump_agenda_day.dart';
import '../support/tasks/agenda_tasks.dart';

// Wide enough for a block of any day to have its box, and low.
const Size _window = Size(1920, 640);

final Day _tuesday = Day(2026, 12, 22);
final Day _friday = Day(2026, 12, 25);
final Day _lastThursday = Day(2026, 12, 17);

/// [task] called by its id, which is how it is told from the others.
Task _named(Task task) => task.copyWith(title: task.id);

final List<Task> _tasks = [
  _named(timedTask('early', start: 7, end: 8, day: _friday)),
  _named(
    timedTask(
      'past',
      start: 20,
      end: 21,
      day: _tuesday,
    ).copyWith(status: TaskStatus.done),
  ),
  // They cross: the second one is beside the first.
  _named(timedTask('b', start: 10, end: 12)),
  _named(timedTask('a', start: 9, end: 11)),
  _named(anyTimeTask('any2', day: _friday)),
  _named(anyTimeTask('any1')),
  _named(anyTimeTask('any0')).copyWith(position: -1),
  _named(anyTimeTask('plate', day: _tuesday)).copyWith(status: TaskStatus.done),
  _named(lateTask('owed', from: _lastThursday)),
];

/// All that Tab goes through in the agenda of [_tasks].
const List<String> _order = [
  'restaurar',
  'segunda-feira',
  'terça-feira',
  'quarta-feira',
  'quinta-feira',
  'sexta-feira',
  'sábado',
  'domingo',
  'plate',
  'Concluir: any0',
  'any0',
  'Concluir: any1',
  'any1',
  'Concluir: any2',
  'any2',
  'Concluir: owed',
  'owed',
  'past',
  'a',
  'Concluir: a',
  'b',
  'Concluir: b',
  'early',
  'Concluir: early',
];

/// Shows the agenda of [_tasks], with a size to be restored.
Future<ProviderContainer> _pump(WidgetTester tester) {
  return pumpAgendaDay(
    tester,
    tasks: _tasks,
    physicalSize: _window,
    overrides: [
      initialAgendaSizeProvider.overrideWithValue(
        AgendaSize.standard.withHourHeight(50),
      ),
    ],
  );
}

/// Presses Tab, or Shift+Tab, until the focus leaves the agenda, and gives what
/// it goes through, with what has it now at the start.
Future<List<String?>> _walk(
  WidgetTester tester, {
  required bool isForward,
}) async {
  bool isInAgenda() {
    final focused = FocusManager.instance.primaryFocus?.context;
    return focused?.findAncestorWidgetOfExactType<Scrollable>() != null ||
        focusedName() == _order.first;
  }

  final names = <String?>[];
  while (isInAgenda() && names.length <= _order.length) {
    names.add(focusedName());
    isForward
        ? await pressTab(tester)
        : await pressWithShift(tester, LogicalKeyboardKey.tab);
    await tester.pump();
  }
  return names;
}

void main() {
  testWidgets('with the agenda scrolled, Tab goes through it in its order, and '
      'Shift+Tab in the other one', (tester) async {
    await _pump(tester);
    await turnWheel(tester, agendaSight(tester).center, const Offset(0, 200));
    expect(agendaScroll(tester).pixels, 200);
    final restore = find.byKey(const ValueKey('restore'));
    Focus.of(tester.element(restore)).requestFocus();
    await tester.pump();

    expect(await _walk(tester, isForward: true), _order);

    await pressWithShift(tester, LogicalKeyboardKey.tab);
    await tester.pump();
    await turnWheel(tester, agendaSight(tester).center, const Offset(0, -200));
    expect(await _walk(tester, isForward: false), _order.reversed);
  }, variant: onWindows);

  testWidgets('each item that Tab goes to is selected and whole in sight, the '
      'ones of the strips too', (tester) async {
    final container = await _pump(tester);
    container.read(cardFocusProvider('early')).requestQuietly();
    await tester.pump();

    // The box of each one comes first, but a plate has none.
    for (final (id, presses) in [
      ('b', 1),
      ('a', 2),
      ('past', 2),
      ('owed', 1),
      ('any2', 2),
      ('any1', 2),
      ('any0', 2),
      ('plate', 2),
    ]) {
      for (var press = 0; press < presses; press++) {
        await pressWithShift(tester, LogicalKeyboardKey.tab);
        await tester.pump();
      }
      expect(container.read(selectedTaskProvider), id);
      final isInHours = agendaBlock(id).evaluate().isNotEmpty;
      final item = isInHours ? agendaBlock(id) : agendaChip(id);
      expectWholeInSight(tester, item);
      expect(await isRinged(tester, item), isTrue, reason: id);
    }
  }, variant: onWindows);
}
