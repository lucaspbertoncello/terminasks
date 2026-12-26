import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/tasks/task_status.dart';
import 'package:terminasks/ui/board/day/open_day_provider.dart';
import 'package:terminasks/ui/board/filters/search_focus_provider.dart';
import 'package:terminasks/ui/board/focus/new_task_focus_provider.dart';
import 'package:terminasks/ui/board/layer/board_layer.dart';
import 'package:terminasks/ui/board/layer/open_layer_provider.dart';
import 'package:terminasks/ui/board/layer/task_form_target.dart';
import 'package:terminasks/ui/board/selection/selected_task_provider.dart';

import '../../support/input/has_focus.dart';
import '../../support/input/press_character.dart';
import '../../support/input/press_tab.dart';
import '../../support/platform/on_windows.dart';
import '../../support/pump/pump_cards.dart';
import '../../support/pump/pump_columns.dart';
import '../../support/pump/pump_cursor.dart';
import '../../support/pump/pump_layers.dart';

/// Whether the card [id] is in the column of [status].
bool _isIn(TaskStatus status, String id) {
  return find
      .descendant(of: columnOf(status), matching: cardPart(id))
      .evaluate()
      .isNotEmpty;
}

// The tests know no Enter of the keypad on Windows.
TestVariant<Object?> _systemOf(LogicalKeyboardKey key) {
  return key == LogicalKeyboardKey.numpadEnter
      ? const DefaultTestVariant()
      : onWindows;
}

void main() {
  testWidgets('in a text field no key is of the board', (tester) async {
    final container = await pumpCursor(tester, selected: 'task1');
    container.read(searchFocusProvider).requestFocus();
    await tester.pump();

    for (final character in ['j', 'x', 'n', 'd', ']', '?', '/', ':']) {
      final wasTaken = await pressCharacter(tester, character);
      expect(wasTaken, isFalse, reason: character);
    }
    await settleLayer(tester);

    expect(container.read(selectedTaskProvider), 'task1');
    expect(container.read(openLayerProvider), isNull);
    expect(container.read(openDayProvider), Day(2026, 12, 24));
    expect(_isIn(TaskStatus.doing, 'task1'), isTrue);
  }, variant: onWindows);

  for (final layer in const [
    TaskFormLayer(NewTaskTarget()),
    HelpLayer(),
    MonthCalendarLayer(),
  ]) {
    testWidgets('under the ${layer.runtimeType} the board does not answer', (
      tester,
    ) async {
      final container = await pumpCursor(tester, selected: 'task1');
      layersOf(tester).open(layer);
      await settleLayer(tester);

      for (final character in ['j', 'x', 'n', 'd', ']', '/', ':']) {
        await pressCharacter(tester, character);
      }
      await settleLayer(tester);

      expect(container.read(selectedTaskProvider), 'task1');
      expect(container.read(openLayerProvider), layer);
      expect(container.read(openDayProvider), Day(2026, 12, 24));
      expect(_isIn(TaskStatus.doing, 'task1'), isTrue);
    }, variant: onWindows);
  }

  for (final (name, key) in [
    ('Space', LogicalKeyboardKey.space),
    ('Enter', LogicalKeyboardKey.enter),
    ('the Enter of the keypad', LogicalKeyboardKey.numpadEnter),
  ]) {
    testWidgets('$name on a button presses it, and does nothing to the '
        'selected task', (tester) async {
      final container = await pumpCursor(tester, selected: 'task1');
      container.read(newTaskFocusProvider).requestFocus();
      await tester.pump();

      await tester.sendKeyEvent(key);
      await settleLayer(tester);

      final layer = container.read(openLayerProvider);
      expect(layer, isA<TaskFormLayer>());
      expect((layer as TaskFormLayer?)?.target, const NewTaskTarget());
      expect(_isIn(TaskStatus.doing, 'task1'), isTrue);
    }, variant: _systemOf(key));
  }

  testWidgets('Space on the box of a card completes the task once', (
    tester,
  ) async {
    await pumpCursor(tester);
    await pressCharacter(tester, 'j');
    await tester.pump();
    await pressTab(tester);
    expect(hasFocus(tester, cardPart('task0', 'box')), isTrue);

    await tester.sendKeyEvent(LogicalKeyboardKey.space);
    await settleLayer(tester);

    expect(_isIn(TaskStatus.done, 'task0'), isTrue);
  }, variant: onWindows);

  testWidgets('the other keys are of the board also from a button', (
    tester,
  ) async {
    final container = await pumpCursor(tester);
    container.read(newTaskFocusProvider).requestFocus();
    await tester.pump();

    expect(await pressCharacter(tester, 'j'), isTrue);
    await tester.pump();

    expect(hasFocus(tester, cardPart('task0')), isTrue);
  }, variant: onWindows);

  testWidgets('what AltGr writes is what counts', (tester) async {
    final container = await pumpCursor(tester);

    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await tester.sendKeyDownEvent(LogicalKeyboardKey.altRight);
    final wasTaken = await tester.sendKeyEvent(
      LogicalKeyboardKey.keyQ,
      character: '/',
    );
    await tester.sendKeyUpEvent(LogicalKeyboardKey.altRight);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await tester.pump();

    expect(wasTaken, isTrue);
    expect(container.read(searchFocusProvider).hasPrimaryFocus, isTrue);
  }, variant: onWindows);
}
