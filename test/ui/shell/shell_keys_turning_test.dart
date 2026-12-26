import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/tasks/task_status.dart';
import 'package:terminasks/ui/board/day/day_turning_provider.dart';
import 'package:terminasks/ui/board/day/open_day_provider.dart';
import 'package:terminasks/ui/board/filters/search_focus_provider.dart';
import 'package:terminasks/ui/board/focus/card_focus_provider.dart';
import 'package:terminasks/ui/board/layer/open_layer_provider.dart';
import 'package:terminasks/ui/board/selection/selected_task_provider.dart';

import '../../support/drag/card_in_hand.dart';
import '../../support/fakes/fake_day_turn.dart';
import '../../support/input/press_character.dart';
import '../../support/platform/on_windows.dart';
import '../../support/pump/pump_cursor.dart';
import '../../support/pump/pump_layers.dart';

/// Shows the app with `task1` selected and the day that turns.
Future<ProviderContainer> _pumpTurning(WidgetTester tester) {
  return pumpCursor(
    tester,
    selected: 'task1',
    overrides: [dayTurningProvider.overrideWith(FakeDayTurn.new)],
  );
}

void main() {
  testWidgets('while the day turns the keys of the board do nothing, for '
      'nobody, and after it they work', (tester) async {
    final container = await _pumpTurning(tester);

    const characters = ['j', 'x', 'n', 'd', ']', '?', '/', 'f', 'v', ':'];
    for (final character in characters) {
      final wasTaken = await pressCharacter(tester, character);
      expect(wasTaken, isTrue, reason: character);
    }
    await settleLayer(tester);

    expect(container.read(selectedTaskProvider), 'task1');
    expect(container.read(openLayerProvider), isNull);
    expect(container.read(openDayProvider), Day(2026, 12, 24));
    expect(cardsIn(tester, TaskStatus.doing), ['task0', 'task1', 'task2']);

    endDayTurn(container);
    await pressCharacter(tester, ']');
    await settleLayer(tester);
    expect(container.read(openDayProvider), Day(2026, 12, 25));
  }, variant: onWindows);

  for (final key in [
    LogicalKeyboardKey.tab,
    LogicalKeyboardKey.arrowDown,
    LogicalKeyboardKey.arrowRight,
  ]) {
    testWidgets('while the day turns ${key.keyLabel} does not take the focus '
        'to another card', (tester) async {
      final container = await _pumpTurning(tester);
      final card = container.read(cardFocusProvider('task1'))..requestFocus();
      await tester.pump();

      expect(await tester.sendKeyEvent(key), isTrue);
      await tester.pump();

      expect(card.hasPrimaryFocus, isTrue);
      expect(container.read(selectedTaskProvider), 'task1');
    }, variant: onWindows);
  }

  testWidgets('what is written in a field while the day turns is still for '
      'it', (tester) async {
    final container = await _pumpTurning(tester);
    container.read(searchFocusProvider).requestFocus();
    await tester.pump();

    expect(await pressCharacter(tester, 'j'), isFalse);
  }, variant: onWindows);
}
