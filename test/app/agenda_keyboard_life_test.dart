import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/tasks/task.dart';
import 'package:terminasks/domain/tasks/task_status.dart';
import 'package:terminasks/ui/agenda/agenda_provider.dart';
import 'package:terminasks/ui/board/layer/open_layer_provider.dart';
import 'package:terminasks/ui/board/selection/selected_task_provider.dart';

import '../support/cursor/ringed_item.dart';
import '../support/input/has_focus.dart';
import '../support/input/is_with_frame.dart';
import '../support/input/press_character.dart';
import '../support/platform/on_windows.dart';
import '../support/pump/pump_agenda_day.dart';
import '../support/pump/pump_day.dart';
import '../support/pump/pump_layers.dart';
import '../support/tasks/agenda_tasks.dart';

/// Three tasks of today, one after the other.
List<Task> _tasks() => [
  timedTask('a', start: 9, end: 10),
  timedTask('b', start: 11, end: 12),
  timedTask('c', start: 15, end: 16),
];

/// Presses the key that writes [character], and waits for all it does.
Future<void> _press(WidgetTester tester, String character) async {
  await pressCharacter(tester, character);
  await settleLayer(tester);
}

/// Goes to the first block of the day and to the one below, [next].
Future<void> _expectWalks(WidgetTester tester, {required String next}) async {
  await _press(tester, 'g');
  await _press(tester, 'j');
  expect(tester.container().read(selectedTaskProvider), next);
  expect(hasFocus(tester, agendaBlock(next)), isTrue);
}

void main() {
  testWidgets('a day in the agenda with no mouse: after each thing, the keys '
      'still walk', (tester) async {
    final container = await pumpDay(tester, tasks: _tasks());
    Task? task(String id) => container.read(agendaProvider).value?.taskOf(id);

    await _press(tester, 'v');
    expect(agendaPane, findsOneWidget);
    await _press(tester, 'j');
    expect(container.read(selectedTaskProvider), 'a');

    for (final status in [TaskStatus.done, TaskStatus.todo]) {
      await _expectWalks(tester, next: 'b');
      await _press(tester, 'x');
      expect(task('b')?.status, status);
      await _expectWalks(tester, next: 'b');
    }

    await _press(tester, 'e');
    await writeText(tester, 'Lavar o carro');
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await settleLayer(tester);
    expect(task('b')?.title, 'Lavar o carro');
    await _expectWalks(tester, next: 'b');

    await _press(tester, 'd');
    await _press(tester, 's');
    expect(agendaBlock('b'), findsNothing);
    await _press(tester, 'j');
    expect(container.read(selectedTaskProvider), 'a');
    await _expectWalks(tester, next: 'c');

    await _press(tester, '}');
    expect(agendaBlock('c'), findsNothing);
    await _press(tester, '{');
    await _expectWalks(tester, next: 'c');

    await _press(tester, 'V');
    expect(agendaPane, findsNothing);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await _press(tester, 'j');
    expect(container.read(selectedTaskProvider), isIn(['a', 'c']));
  }, variant: onWindows);

  for (final (name, answer) in [
    ('s', (WidgetTester tester) => pressCharacter(tester, 's')),
    (
      'Enter',
      (WidgetTester tester) => tester.sendKeyEvent(LogicalKeyboardKey.enter),
    ),
  ]) {
    testWidgets('once $name deletes a task, nothing is selected and nothing '
        'has the focus', (tester) async {
      final ProviderContainer container = await pumpAgendaDay(
        tester,
        tasks: _tasks(),
      );
      await _press(tester, 'j');
      await _press(tester, 'j');

      await _press(tester, 'd');
      expect(container.read(openLayerProvider), isNotNull);
      await answer(tester);
      await settleLayer(tester);

      expect(agendaBlock('b'), findsNothing);
      expect(container.read(selectedTaskProvider), isNull);
      expect(isWithFrame(), isTrue);
      for (final id in ['a', 'c']) {
        expect(await isRinged(tester, agendaBlock(id)), isFalse);
      }
    }, variant: onWindows);
  }

  testWidgets('who walks on right after the answer stays where it went', (
    tester,
  ) async {
    final container = await pumpAgendaDay(tester, tasks: _tasks());
    await _press(tester, 'j');
    await _press(tester, 'd');

    await pressCharacter(tester, 's');
    await pressCharacter(tester, 'j');
    await settleLayer(tester);

    expect(agendaBlock('a'), findsNothing);
    expect(container.read(selectedTaskProvider), 'b');
    expect(hasFocus(tester, agendaBlock('b')), isTrue);
  }, variant: onWindows);

  testWidgets('a task that another answer keeps has the ring and the focus', (
    tester,
  ) async {
    final container = await pumpAgendaDay(tester, tasks: _tasks());
    await _press(tester, 'j');
    await _press(tester, 'd');
    await _press(tester, 'k');

    expect(container.read(openLayerProvider), isNull);
    expect(container.read(selectedTaskProvider), 'a');
    expect(hasFocus(tester, agendaBlock('a')), isTrue);
    expect(await isRinged(tester, agendaBlock('a')), isTrue);
  }, variant: onWindows);
}
