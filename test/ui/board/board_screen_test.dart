import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/domain/tasks/task_status.dart';
import 'package:terminasks/ui/board/filters/search_focus_provider.dart';
import 'package:terminasks/ui/board/selection/selected_task_provider.dart';
import 'package:terminasks/ui/tone/tone_provider.dart';

import '../../support/input/has_focus.dart';
import '../../support/input/press_tone_key.dart';
import '../../support/input/scroll_with_two_fingers.dart';
import '../../support/input/turn_wheel.dart';
import '../../support/platform/on_windows.dart';
import '../../support/pump/pump_cards.dart';
import '../../support/pump/pump_day.dart';
import '../../support/tasks/sample_task.dart';
import '../../support/tasks/tasks_in_a_row.dart';

/// Looks for [text] and leaves the search with Enter.
Future<void> _search(
  WidgetTester tester,
  ProviderContainer container,
  String text,
) async {
  container.read(searchFocusProvider).requestFocus();
  await tester.pump();
  if (text.isNotEmpty) {
    tester.testTextInput.enterText(text);
    await tester.pump();
  }
  await tester.testTextInput.receiveAction(TextInputAction.done);
  await tester.pump();
}

void main() {
  testWidgets('Enter in the search selects the first card found, and gives it '
      'the focus', (tester) async {
    final container = await pumpDay(
      tester,
      tasks: [
        sampleTask(id: 'other').copyWith(title: 'Lavar o carro'),
        ...tasksInARow(TaskStatus.done, 1, name: 'done'),
        ...tasksInARow(TaskStatus.doing, 2, name: 'doing'),
      ],
    );

    await _search(tester, container, 'plantas');

    expect(cardPart('other'), findsNothing);
    expect(container.read(selectedTaskProvider), 'doing0');
    expect(hasFocus(tester, cardPart('doing0')), isTrue);
  }, variant: onWindows);

  testWidgets('Enter in the search leaves the selected card selected', (
    tester,
  ) async {
    final container = await pumpDay(
      tester,
      tasks: tasksInARow(TaskStatus.doing, 2),
    );
    container.read(selectedTaskProvider.notifier).select('task1');

    await _search(tester, container, '');

    expect(container.read(selectedTaskProvider), 'task1');
    expect(container.read(searchFocusProvider).hasFocus, isFalse);
  }, variant: onWindows);

  testWidgets('Enter in a search that finds nothing selects nothing, and the '
      'keys of the app still work', (tester) async {
    final container = await pumpDay(tester, tasks: [sampleTask()]);

    await _search(tester, container, 'xyz');

    expect(container.read(selectedTaskProvider), isNull);
    expect(container.read(searchFocusProvider).hasFocus, isFalse);
    expect(await pressToneKey(tester), isTrue);
    expect(container.read(toneProvider), Tone.light);
    await tester.pump(const Duration(seconds: 3));
  }, variant: onWindows);

  testWidgets('two fingers scroll a full column', (tester) async {
    await pumpDay(tester, tasks: tasksInARow(TaskStatus.todo, 30));
    final place = tester.getCenter(cardPart('task1'));
    await turnWheel(tester, place, const Offset(0, 300));
    final before = tester.getTopLeft(cardPart('task9')).dy;

    await scrollWithTwoFingers(tester, place);
    await tester.pumpAndSettle();

    expect(tester.getTopLeft(cardPart('task9')).dy, greaterThan(before));
  }, variant: onWindows);
}
