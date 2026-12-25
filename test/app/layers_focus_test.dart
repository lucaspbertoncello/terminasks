import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/board/focus/card_focus_provider.dart';
import 'package:terminasks/ui/board/layer/board_layer.dart';
import 'package:terminasks/ui/board/selection/selected_task_provider.dart';
import 'package:terminasks/ui/tone/tone_provider.dart';

import '../support/input/click_on.dart';
import '../support/input/has_focus.dart';
import '../support/input/press_tone_key.dart';
import '../support/platform/on_windows.dart';
import '../support/pump/pump_calendar.dart';
import '../support/pump/pump_cards.dart';
import '../support/pump/pump_day.dart';
import '../support/pump/pump_layers.dart';
import '../support/pump/pump_task_form.dart';
import '../support/tasks/sample_task.dart';

/// An empty place of the board, away from what opens over it.
const Offset _emptyPlace = Offset(1600, 200);

Finder _focusable(Finder part) {
  return find.descendant(
    of: part,
    matching: find.byType(FocusableActionDetector),
  );
}

/// Whether the focus is with the app itself, on nothing that is seen.
bool _isWithFrame() => FocusManager.instance.primaryFocus is FocusScopeNode;

Future<void> _clickAt(WidgetTester tester, Offset place) async {
  await tester.tapAt(place, kind: PointerDeviceKind.mouse);
  await settleLayer(tester);
}

void main() {
  testWidgets('a form of a new task gives the focus back to its button, also '
      'when nothing is saved', (tester) async {
    await pumpDay(tester);
    await openNewTask(tester);
    expect(hasFocus(tester, formPart('titleField')), isTrue);

    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await settleLayer(tester);

    expect(hasFocus(tester, newTaskButton), isTrue);
  }, variant: onWindows);

  testWidgets('the form of a task gives the focus back to its card, and the '
      'column stays where it is', (tester) async {
    final container = await pumpDay(tester, tasks: [sampleTask()]);
    await openTask(tester, 't1');

    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await settleLayer(tester);

    expect(hasFocus(tester, cardPart('t1')), isTrue);
    expect(container.read(cardFocusProvider('t1')).isQuiet, isTrue);
  }, variant: onWindows);

  for (final (name, close) in <(String, Future<void> Function(WidgetTester))>[
    ('Esc', (tester) => tester.sendKeyEvent(LogicalKeyboardKey.escape)),
    (
      'a chosen day',
      (tester) => clickOn(tester, calendarDay(Day(2026, 12, 10))),
    ),
    ('the date', (tester) => clickOn(tester, boardDate)),
  ]) {
    testWidgets('closed by $name, the calendar gives the focus back to the '
        'date', (tester) async {
      await pumpDay(tester);
      await clickOnDate(tester);
      expect(calendarPanel, findsOneWidget);

      await close(tester);
      await settleLayer(tester);

      expect(calendarPanel, findsNothing);
      expect(hasFocus(tester, _focusable(boardDate)), isTrue);
    }, variant: onWindows);
  }

  testWidgets('closed by a click in the search, the calendar leaves the focus '
      'there', (tester) async {
    await pumpDay(tester);
    await clickOnDate(tester);

    await clickOn(tester, find.byType(EditableText));
    await settleLayer(tester);

    expect(calendarPanel, findsNothing);
    expect(
      tester.widget<EditableText>(find.byType(EditableText)).focusNode.hasFocus,
      isTrue,
    );
  }, variant: onWindows);

  testWidgets('closed by a click on nothing, the calendar leaves the focus '
      'with the app, and the keys work', (tester) async {
    final container = await pumpDay(tester);
    await clickOnDate(tester);

    await _clickAt(tester, _emptyPlace);

    expect(calendarPanel, findsNothing);
    expect(_isWithFrame(), isTrue);
    expect(await pressToneKey(tester), isTrue);
    expect(container.read(toneProvider), Tone.light);
  }, variant: onWindows);

  testWidgets('the help gives the focus back to the selected card', (
    tester,
  ) async {
    final container = await pumpDay(tester, tasks: [sampleTask()]);
    await clickOn(tester, cardPart('t1', 'title'));
    await settleLayer(tester);

    layersOf(tester).open(const HelpLayer());
    await settleLayer(tester);
    expect(hasFocus(tester, cardPart('t1')), isFalse);
    layersOf(tester).close();
    await settleLayer(tester);

    expect(hasFocus(tester, cardPart('t1')), isTrue);
    expect(container.read(cardFocusProvider('t1')).isQuiet, isTrue);
  }, variant: onWindows);

  testWidgets('with no card selected, the help leaves the focus with the app', (
    tester,
  ) async {
    await pumpDay(tester, tasks: [sampleTask()]);
    layersOf(tester).open(const HelpLayer());
    await settleLayer(tester);

    layersOf(tester).close();
    await settleLayer(tester);

    expect(_isWithFrame(), isTrue);
    expect(await pressToneKey(tester), isTrue);
  }, variant: onWindows);

  testWidgets('a form opened by its button selects no card again', (
    tester,
  ) async {
    final container = await pumpDay(tester, tasks: [sampleTask()]);
    await clickOn(tester, cardPart('t1', 'title'));
    await settleLayer(tester);
    expect(hasFocus(tester, cardPart('t1')), isTrue);
    container.read(selectedTaskProvider.notifier).clear();

    await openNewTask(tester);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await settleLayer(tester);

    expect(container.read(selectedTaskProvider), isNull);
  }, variant: onWindows);

  testWidgets('a task saved to another day leaves the focus with the app, and '
      'the keys work', (tester) async {
    await pumpDay(tester, tasks: [sampleTask()]);
    await openTask(tester, 't1');
    await clickOn(tester, formPart('dayField'));
    await settleLayer(tester);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await settleLayer(tester);

    await clickOn(tester, formPart('submit'));
    await settleLayer(tester);

    expect(formBox, findsNothing);
    expect(cardPart('t1'), findsNothing);
    expect(_isWithFrame(), isTrue);
    expect(await pressToneKey(tester), isTrue);
    await tester.pump(const Duration(seconds: 4));
  }, variant: onWindows);
}
