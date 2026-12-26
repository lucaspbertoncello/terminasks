import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/tasks/tasks_repository_provider.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/tasks/task.dart';
import 'package:terminasks/domain/tasks/task_status.dart';
import 'package:terminasks/ui/board/layer/open_layer_provider.dart';

import '../support/input/has_focus.dart';
import '../support/input/press_character.dart';
import '../support/motion/trip_scene.dart';
import '../support/platform/on_windows.dart';
import '../support/pump/pump_cards.dart';
import '../support/pump/pump_day.dart';
import '../support/pump/pump_layers.dart';
import '../support/pump/pump_task_form.dart';
import '../support/tasks/tasks_in_a_row.dart';

/// Enough cards in the first two columns to be behind the whole form.
final List<Task> _tasks = [
  ...tasksInARow(TaskStatus.todo, 8),
  ...tasksInARow(TaskStatus.doing, 8, name: 'busy'),
];

/// The task whose card is at [place], behind the form.
String _taskAt(WidgetTester tester, Offset place) {
  return _tasks
      .map((task) => task.id)
      .singleWhere((id) => tester.getRect(cardPart(id)).contains(place));
}

Future<List<Task>?> _saved(WidgetTester tester, ProviderContainer container) {
  return tester.runAsync(
    () => container.read(tasksRepositoryProvider).ofDay(Day(2026, 12, 24)),
  );
}

/// Clicks twice at [place], the second time while the form leaves.
Future<void> _clickTwice(WidgetTester tester, Offset place) async {
  await tester.tapAt(place, kind: PointerDeviceKind.mouse);
  await waitForDatabase(tester);
  await tester.pump(const Duration(milliseconds: 80));
  expect(formBox, findsOneWidget);
  expect(tester.container().read(openLayerProvider), isNull);
  await tester.tapAt(place, kind: PointerDeviceKind.mouse);
  await settleLayer(tester);
}

void main() {
  for (final (name, find) in <(String, Offset Function(WidgetTester))>[
    ('salvar', (tester) => tester.getCenter(formPart('submit'))),
    ('the dark ground', (_) => besideTheBox),
  ]) {
    testWidgets('the second of two clicks on $name does nothing to the card '
        'behind it, and the edited one keeps the focus', (tester) async {
      final container = await pumpDay(tester, tasks: _tasks);
      final before = await _saved(tester, container);
      await openTask(tester, 'busy0');
      final place = find(tester);
      expect(_taskAt(tester, place), isNot('busy0'));

      await _clickTwice(tester, place);

      expect(formBox, findsNothing);
      expect(await _saved(tester, container), before);
      expect(container.selected, 'busy0');
      expect(hasFocus(tester, cardPart('busy0')), isTrue);
    }, variant: onWindows);
  }

  testWidgets('after two clicks on cancelar, the button of a new task has the '
      'focus, and no card is selected', (tester) async {
    final container = await pumpDay(tester, tasks: _tasks);
    await openNewTask(tester);
    final place = tester.getCenter(formPart('cancel'));
    expect(_taskAt(tester, place), isNotEmpty);

    await _clickTwice(tester, place);

    expect(container.selected, isNull);
    expect(hasFocus(tester, newTaskButton), isTrue);
  }, variant: onWindows);

  testWidgets('a click while the form leaves does not take the keys from who '
      'went on without waiting', (tester) async {
    final container = await pumpDay(tester, tasks: _tasks);
    await openTask(tester, 'busy0');
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pump();
    await pressCharacter(tester, 'j');
    await tester.pump(const Duration(milliseconds: 40));
    expect(container.selected, 'busy1');

    await tester.tapAt(besideTheBox, kind: PointerDeviceKind.mouse);
    await settleLayer(tester);

    expect(container.selected, 'busy1');
    expect(hasFocus(tester, cardPart('busy1')), isTrue);
  }, variant: onWindows);
}
