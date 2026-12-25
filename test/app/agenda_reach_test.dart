import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/ui/board/layer/open_layer_provider.dart';
import 'package:terminasks/ui/board/selection/selected_task_provider.dart';

import '../support/clock/running_clock.dart';
import '../support/cursor/ringed_item.dart';
import '../support/input/has_focus.dart';
import '../support/input/press_character.dart';
import '../support/input/press_tab.dart';
import '../support/input/press_with_shift.dart';
import '../support/input/turn_wheel.dart';
import '../support/platform/on_windows.dart';
import '../support/pump/pump_agenda_day.dart';
import '../support/pump/pump_layers.dart';
import '../support/tasks/agenda_tasks.dart';

// Wide enough for a block of any day to have its box, and low.
const Size _window = Size(1920, 640);

/// Turns the wheel over the agenda until it is scrolled to [pixels].
Future<void> _scrollTo(WidgetTester tester, double pixels) async {
  final by = pixels - agendaScroll(tester).pixels;
  await turnWheel(tester, agendaSight(tester).center, Offset(0, by));
  expect(agendaScroll(tester).pixels, pixels);
}

/// Gives the focus to the last day of the header, right before the items.
Future<void> _focusSunday(WidgetTester tester) async {
  final sunday = agendaDay(Day(2026, 12, 27));
  final inside = find.descendant(of: sunday, matching: find.byType(Text));
  Focus.of(tester.element(inside.first)).requestFocus();
  await tester.pump();
  expect(hasFocus(tester, sunday), isTrue);
}

/// Expects the agenda to be where it is a minute later, much later and when the
/// week changes.
Future<void> _expectStays(WidgetTester tester) async {
  final left = agendaScroll(tester).pixels;
  for (final wait in const [Duration(minutes: 1), Duration(minutes: 14)]) {
    await tester.pump(wait);
    expect(agendaScroll(tester).pixels, left);
  }
  await openInAgenda(tester, Day(2026, 12, 31));
  expect(agendaScroll(tester).pixels, left);
}

void main() {
  testWidgets('after G takes to a block out of sight, the agenda stays there', (
    tester,
  ) async {
    final container = await pumpAgendaDay(
      tester,
      tasks: [
        timedTask('morning', start: 7, end: 8),
        timedTask('night', start: 21, end: 23),
      ],
      physicalSize: _window,
      readNow: runningClock(tester),
    );
    container.read(selectedTaskProvider.notifier).select('morning');
    final opened = agendaScroll(tester).pixels;

    await pressCharacter(tester, 'G');
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    expect(hasFocus(tester, agendaBlock('night')), isTrue);
    expect(agendaScroll(tester).pixels, greaterThan(opened));
    await _expectStays(tester);
  }, variant: onWindows);

  testWidgets('after Tab goes to a block, the agenda stays there', (
    tester,
  ) async {
    await pumpAgendaDay(
      tester,
      // In sight as the agenda opens: there is nothing to scroll.
      tasks: [timedTask('noon', start: 13, end: 14)],
      physicalSize: _window,
      readNow: runningClock(tester),
    );
    final opened = agendaScroll(tester).pixels;
    await _focusSunday(tester);

    await pressTab(tester);
    await tester.pump(const Duration(seconds: 1));

    expect(hasFocus(tester, agendaBlock('noon')), isTrue);
    expect(agendaScroll(tester).pixels, opened);
    await _expectStays(tester);
  }, variant: onWindows);

  testWidgets('Tab shows at once the whole block that it goes to, down and up, '
      'and selects it', (tester) async {
    final container = await pumpAgendaDay(
      tester,
      tasks: [
        timedTask('morning', start: 7, end: 9),
        timedTask('night', start: 21, end: 23),
      ],
      physicalSize: _window,
    );
    Future<void> expectShown(String id) async {
      expectWholeInSight(tester, agendaBlock(id));
      expect(container.read(selectedTaskProvider), id);
      expect(await isRinged(tester, agendaBlock(id)), isTrue);
    }

    await _scrollTo(tester, 300);
    await _focusSunday(tester);
    await pressTab(tester);
    await expectShown('morning');

    await pressTab(tester);
    await pressTab(tester);
    await expectShown('night');

    // The box of the first one, and then the block.
    for (var press = 0; press < 2; press++) {
      await pressWithShift(tester, LogicalKeyboardKey.tab);
      await tester.pump();
      await expectShown('morning');
    }
  }, variant: onWindows);

  testWidgets('from a block that was scrolled away, Tab to its box shows it '
      'again', (tester) async {
    await pumpAgendaDay(
      tester,
      tasks: [timedTask('morning', start: 7, end: 9)],
      physicalSize: _window,
    );
    await pressCharacter(tester, 'j');
    await tester.pump(const Duration(seconds: 1));
    await _scrollTo(tester, 300);

    await pressTab(tester);

    expectWholeInSight(tester, agendaBlock('morning'));
  }, variant: onWindows);

  testWidgets('a press on a block selects it where it is: the agenda only '
      'scrolls when the click opens it', (tester) async {
    final container = await pumpAgendaDay(
      tester,
      tasks: [
        timedTask('morning', start: 7, end: 8),
        timedTask('noon', start: 12, end: 14),
      ],
      physicalSize: _window,
    );
    await pressCharacter(tester, 'j');
    await tester.pump(const Duration(seconds: 1));
    final block = agendaBlock('noon');
    final hidden = tester.getRect(block).top + 40 - agendaSight(tester).top;
    await _scrollTo(tester, agendaScroll(tester).pixels + hidden);
    final left = agendaScroll(tester).pixels;

    final mouse = await tester.startGesture(
      Offset(tester.getCenter(block).dx, agendaSight(tester).top + 20),
      kind: PointerDeviceKind.mouse,
    );
    await tester.pump(const Duration(seconds: 1));

    expect(agendaScroll(tester).pixels, left);
    expect(container.read(selectedTaskProvider), 'noon');
    expect(hasFocus(tester, block), isTrue);
    await mouse.moveTo(Offset.zero);
    await mouse.up();
    await settleLayer(tester);
    expect(container.read(openLayerProvider), isNull);
    expect(container.read(selectedTaskProvider), 'noon');
  }, variant: onWindows);
}
