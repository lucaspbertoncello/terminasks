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
import '../support/input/focus_ring.dart';
import '../support/input/focused_name.dart';
import '../support/input/is_with_frame.dart';
import '../support/input/press_character.dart';
import '../support/input/press_tab.dart';
import '../support/input/press_with_shift.dart';
import '../support/platform/on_windows.dart';
import '../support/pump/pump_agenda_day.dart';
import '../support/tasks/agenda_tasks.dart';

final Day _tuesday = Day(2026, 12, 22);

/// [task] called by its id, which is how it is told from the others.
Task _named(Task task) => task.copyWith(title: task.id);

/// A task in the hours and one of any time, of today, and two done ones, both
/// plates, on Tuesday.
Future<ProviderContainer> _pump(WidgetTester tester) {
  return pumpAgendaDay(
    tester,
    tasks: [
      _named(timedTask('block', start: 9, end: 10)),
      _named(anyTimeTask('chip')),
      for (final task in [
        timedTask('past', start: 9, end: 10, day: _tuesday),
        anyTimeTask('plate', day: _tuesday),
      ])
        _named(task).copyWith(status: TaskStatus.done),
    ],
  );
}

void main() {
  for (final (name, id, press)
      in <(String, String, Future<void> Function(WidgetTester)?)>[
        ('block', 'block', null),
        ('Concluir: block', 'block', pressTab),
        ('chip', 'chip', null),
        (
          'Concluir: chip',
          'chip',
          (tester) => pressWithShift(tester, LogicalKeyboardKey.tab),
        ),
        ('past', 'past', null),
        ('plate', 'plate', null),
      ]) {
    testWidgets('Esc leaves no ring from "$name"', (tester) async {
      final container = await _pump(tester);
      container.read(cardFocusProvider(id)).requestFocus();
      await tester.pump();
      await press?.call(tester);
      await tester.pump();
      expect(focusedName(), name);
      expect(container.read(selectedTaskProvider), id);

      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pump();

      expect(container.read(selectedTaskProvider), isNull);
      expect(isWithFrame(), isTrue);
      expect(focusRing, findsNothing);
      final isInHours = agendaBlock(id).evaluate().isNotEmpty;
      final item = isInHours ? agendaBlock(id) : agendaChip(id);
      expect(await isRinged(tester, item), isFalse);
    }, variant: onWindows);
  }

  testWidgets('Esc leaves the focus of a day of the header where it is', (
    tester,
  ) async {
    final container = await _pump(tester);
    await pressCharacter(tester, 'j');
    expect(container.read(selectedTaskProvider), 'past');
    final monday = agendaDay(Day(2026, 12, 21));
    final inside = find.descendant(of: monday, matching: find.byType(Text));
    Focus.of(tester.element(inside.first)).requestFocus();
    await tester.pump();

    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pump();

    expect(container.read(selectedTaskProvider), isNull);
    expect(focusedName(), 'segunda-feira');
  }, variant: onWindows);
}
