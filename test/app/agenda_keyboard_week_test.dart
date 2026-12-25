import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/tasks/task_status.dart';
import 'package:terminasks/ui/agenda/agenda_provider.dart';
import 'package:terminasks/ui/board/day/open_day_provider.dart';
import 'package:terminasks/ui/board/layer/open_layer_provider.dart';
import 'package:terminasks/ui/board/selection/selected_task_provider.dart';

import '../support/cursor/ringed_item.dart';
import '../support/input/press_character.dart';
import '../support/platform/on_windows.dart';
import '../support/pump/pump_agenda_day.dart';
import '../support/pump/pump_layers.dart';
import '../support/tasks/agenda_tasks.dart';

typedef _Press = Future<void> Function(WidgetTester tester);

final Day _today = Day(2026, 12, 24);

_Press _writes(String character) =>
    (tester) => pressCharacter(tester, character);

_Press _presses(LogicalKeyboardKey key) =>
    (tester) => tester.sendKeyEvent(key);

/// Two tasks in the hours of today, with the first one selected.
Future<ProviderContainer> _pump(WidgetTester tester) async {
  final container = await pumpAgendaDay(
    tester,
    tasks: [
      timedTask('a', start: 9, end: 10),
      timedTask('b', start: 11, end: 12),
    ],
  );
  await pressCharacter(tester, 'j');
  await tester.pump();
  expect(container.read(selectedTaskProvider), 'a');
  return container;
}

void main() {
  testWidgets('a task that is selected in another week is not touched, and has '
      'its ring when its week is back', (tester) async {
    final container = await _pump(tester);
    await pressCharacter(tester, '}');
    await settleLayer(tester);
    expect(agendaBlock('a'), findsNothing);

    for (final press in [
      for (final character in ['x', 'L', 'H', 'e', 'd']) _writes(character),
      _presses(LogicalKeyboardKey.space),
      _presses(LogicalKeyboardKey.enter),
      _presses(LogicalKeyboardKey.delete),
    ]) {
      await press(tester);
      await settleLayer(tester);
      expect(container.read(openLayerProvider), isNull);
    }
    await pressCharacter(tester, '{');
    await settleLayer(tester);

    expect(
      container.read(agendaProvider).value?.taskOf('a')?.status,
      TaskStatus.todo,
    );
    expect(await isRinged(tester, agendaBlock('a')), isTrue);
    await pressCharacter(tester, 'j');
    expect(container.read(selectedTaskProvider), 'b');
  }, variant: onWindows);

  testWidgets('the keys of the days open them, and the selection stays', (
    tester,
  ) async {
    final container = await _pump(tester);

    for (final (character, day) in [
      (']', _today.addDays(1)),
      ('[', _today),
      ('1', Day(2026, 12, 21)),
      ('7', Day(2026, 12, 27)),
      ('}', Day(2027, 1, 3)),
      ('{', Day(2026, 12, 27)),
      ('t', _today),
    ]) {
      await pressCharacter(tester, character);
      await settleLayer(tester);

      expect(container.read(openDayProvider), day);
      expect(container.read(selectedTaskProvider), 'a');
    }
    expect(await isRinged(tester, agendaBlock('a')), isTrue);
  }, variant: onWindows);
}
