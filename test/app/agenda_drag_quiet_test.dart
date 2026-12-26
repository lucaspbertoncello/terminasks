import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/tasks/tasks_repository_provider.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/views/app_view.dart';
import 'package:terminasks/ui/agenda/item/agenda_block_face.dart';
import 'package:terminasks/ui/board/day/open_day_provider.dart';
import 'package:terminasks/ui/board/layer/open_layer_provider.dart';
import 'package:terminasks/ui/board/selection/selected_task_provider.dart';
import 'package:terminasks/ui/views/view_provider.dart';

import '../support/drag/block_in_hand.dart';
import '../support/input/has_focus.dart';
import '../support/input/press_character.dart';
import '../support/motion/change_board.dart';
import '../support/platform/on_windows.dart';
import '../support/pump/pump_agenda_day.dart';
import '../support/pump/pump_layers.dart';
import '../support/pump/pump_notes.dart' show notesButton;
import '../support/tasks/agenda_tasks.dart';
import '../support/tasks/sample_task.dart';

final Day _friday = Day(2026, 12, 25);

final Finder _tooltip = find.text('Regar as plantas · 16:00–18:00');

bool _isLit(WidgetTester tester, String id) {
  final face = find.descendant(
    of: agendaBlock(id),
    matching: find.byType(AgendaBlockFace),
  );
  return tester.widget<AgendaBlockFace>(face).isHovered;
}

Future<ProviderContainer> _pumpTwo(WidgetTester tester) {
  return pumpAgendaDay(
    tester,
    tasks: [
      timedTask('noon', start: 12, end: 14),
      timedTask('party', start: 16, end: 18, day: _friday),
    ],
  );
}

void main() {
  testWidgets('a block under the mouse that drags neither lights up nor shows '
      'its tooltip', (tester) async {
    await _pumpTwo(tester);
    final hand = await BlockInHand.take(tester, 'noon');
    await hand.bringMouseTo(tester.getCenter(agendaBlock('party')));

    await tester.pump(const Duration(milliseconds: 700));
    await tester.pump();

    expect(_isLit(tester, 'party'), isFalse);
    expect(_tooltip, findsNothing);
    // It is there: with nothing in the hand, and the mouse still, it lights up.
    await hand.loseMouse();
    await tester.pump();
    expect(_isLit(tester, 'party'), isTrue);
  }, variant: onWindows);

  testWidgets('nor does what is outside of the agenda show its tooltip', (
    tester,
  ) async {
    await _pumpTwo(tester);
    final hand = await BlockInHand.take(tester, 'noon');
    await hand.bringMouseTo(tester.getCenter(notesButton));

    await tester.pump(const Duration(milliseconds: 700));
    await tester.pump();

    expect(agendaDragOf(tester), isNotNull);
    expect(find.text('notas (b)'), findsNothing);
    // It is there: with nothing in the hand, and the mouse still, it shows.
    await hand.loseMouse();
    await tester.pump();
    expect(find.text('notas (b)'), findsOneWidget);
  }, variant: onWindows);

  testWidgets('Tab and the arrows do not take the focus from the block', (
    tester,
  ) async {
    final container = await _pumpTwo(tester);
    final hand = await BlockInHand.take(tester, 'noon');
    await tester.pump();

    for (final key in [
      LogicalKeyboardKey.tab,
      LogicalKeyboardKey.arrowDown,
      LogicalKeyboardKey.arrowRight,
    ]) {
      final wasTaken = await tester.sendKeyEvent(key);
      await tester.pump();

      expect(wasTaken, isTrue, reason: key.debugName);
      expect(hasFocus(tester, agendaBlock('noon')), isTrue);
      expect(container.read(selectedTaskProvider), 'noon');
    }
    // With nothing in the hand, they walk.
    await hand.loseMouse();
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pump();
    expect(hasFocus(tester, agendaBlock('party')), isTrue);
  }, variant: onWindows);

  testWidgets('the mode is MOVER, and the keys and the views wait for the '
      'end', (tester) async {
    final container = await _pumpTwo(tester);
    final hand = await BlockInHand.take(tester, 'noon');
    expect(find.text('MOVER'), findsOneWidget);

    for (final character in ['j', 'x', 'n', 'd', ']', '}', '?', 'v']) {
      final wasTaken = await pressCharacter(tester, character);
      expect(wasTaken, isTrue, reason: character);
    }
    await settleLayer(tester);

    expect(agendaDragOf(tester), isNotNull);
    expect(container.read(selectedTaskProvider), 'noon');
    expect(container.read(openLayerProvider), isNull);
    expect(container.read(openDayProvider), sampleTask().day);
    expect(container.read(viewProvider), AppView.agenda);

    await hand.loseMouse();
    expect(find.text('NORMAL'), findsOneWidget);
    await pressCharacter(tester, ']');
    await settleLayer(tester);
    expect(container.read(openDayProvider), _friday);
  }, variant: onWindows);

  testWidgets('what changes in the database shows only once the drag is '
      'over', (tester) async {
    final container = await _pumpTwo(tester);
    final hand = await BlockInHand.take(tester, 'noon');
    await hand.bringToDay(_friday);

    await changeBoard(tester, container, (tasks) => tasks.delete('party'));
    await changeBoard(
      tester,
      container,
      (tasks) => tasks.add(timedTask('new', start: 8, end: 10)),
    );
    await tester.pump(const Duration(seconds: 1));
    expect(agendaBlock('party'), findsOneWidget);
    expect(agendaBlock('new'), findsNothing);

    await hand.loseMouse();
    await tester.pump();
    expect(agendaBlock('party'), findsNothing);
    expect(agendaBlock('new'), findsOneWidget);
  }, variant: onWindows);

  testWidgets('a task that is deleted while its block is dragged is gone when '
      'it is dropped', (tester) async {
    final container = await _pumpTwo(tester);
    final hand = await BlockInHand.take(tester, 'noon');
    await hand.bringToDay(_friday);
    await changeBoard(tester, container, (tasks) => tasks.delete('noon'));
    expect(agendaBlock('noon'), findsOneWidget);

    await hand.drop();

    expect(agendaDragOf(tester), isNull);
    expect(agendaBlock('noon'), findsNothing);
    final tasks = container.read(tasksRepositoryProvider);
    expect(await tester.runAsync(() => tasks.find('noon')), isNull);
  }, variant: onWindows);
}
