import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/board/day/open_day_provider.dart';
import 'package:terminasks/ui/board/focus/card_focus_provider.dart';
import 'package:terminasks/ui/board/focus/new_task_focus_provider.dart';
import 'package:terminasks/ui/board/layer/board_layer.dart';
import 'package:terminasks/ui/board/layer/open_layer_provider.dart';
import 'package:terminasks/ui/board/selection/selected_task_provider.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';

import '../support/input/click_on.dart';
import '../support/input/has_focus.dart';
import '../support/input/press_character.dart';
import '../support/pixels/style_of.dart';
import '../support/platform/on_windows.dart';
import '../support/pump/pump_cards.dart';
import '../support/pump/pump_cursor.dart';
import '../support/pump/pump_layers.dart';

const String _question =
    'excluir "Regar as plantas"? s confirma, outra tecla cancela';
const String _cancelled = 'cancelado';

/// Asks, with [key], to delete the task `task1`, whose card has the focus.
Future<void> _ask(
  WidgetTester tester, {
  LogicalKeyboardKey key = LogicalKeyboardKey.keyD,
  String? character = 'd',
}) async {
  final container = await pumpCursor(tester);
  container.read(cardFocusProvider('task1')).requestFocus();
  await tester.pump();
  expect(await tester.sendKeyEvent(key, character: character), isTrue);
  await tester.pump();
}

void main() {
  for (final (key, character) in [
    (LogicalKeyboardKey.keyD, 'd'),
    (LogicalKeyboardKey.delete, null),
  ]) {
    testWidgets('${key.keyLabel} asks at the foot, in red, until it is '
        'answered', (tester) async {
      await _ask(tester, key: key, character: character);

      expect(styleOf(tester, _question)?.color, clayPalette(Tone.dark).red);
      expect(find.text('NORMAL'), findsOneWidget);
      expect(backdrop, findsNothing);
      expect(hasFocus(tester, cardPart('task1')), isTrue);
      expect(cardPart('task1'), findsOneWidget);
      await tester.pump(const Duration(minutes: 1));
      expect(find.text(_question), findsOneWidget);
    }, variant: onWindows);
  }

  testWidgets('the screen reader hears the question once', (tester) async {
    await _ask(tester);
    await tester.pump(const Duration(seconds: 1));

    expect(tester.takeAnnouncements().map((said) => said.message), [_question]);
  }, variant: onWindows);

  testWidgets('any other key cancels, does nothing else, and it is said for '
      '1,4 s', (tester) async {
    await _ask(tester);
    final container = tester.container();

    expect(await pressCharacter(tester, ']'), isTrue);
    await tester.pump();

    expect(container.read(openLayerProvider), isNull);
    expect(container.read(openDayProvider), Day(2026, 12, 24));
    expect(cardPart('task1'), findsOneWidget);
    expect(styleOf(tester, _cancelled)?.color, clayPalette(Tone.dark).fg);
    await tester.pump(const Duration(milliseconds: 1399));
    expect(find.text(_cancelled), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 1));
    expect(find.text(_cancelled), findsNothing);
  }, variant: onWindows);

  testWidgets('Esc cancels and leaves the cursor and the focus on the card', (
    tester,
  ) async {
    await _ask(tester);

    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await settleLayer(tester);

    expect(tester.container().read(openLayerProvider), isNull);
    expect(tester.container().read(selectedTaskProvider), 'task1');
    expect(hasFocus(tester, cardPart('task1')), isTrue);
  }, variant: onWindows);

  testWidgets('Tab cancels, and the focus does not move', (tester) async {
    await _ask(tester);

    expect(await tester.sendKeyEvent(LogicalKeyboardKey.tab), isTrue);
    await tester.pump();

    final container = tester.container();
    expect(container.read(openLayerProvider), isNull);
    // The card itself, and not the box inside of it.
    expect(container.read(cardFocusProvider('task1')).hasPrimaryFocus, isTrue);
  }, variant: onWindows);

  testWidgets('Shift alone does not answer', (tester) async {
    await _ask(tester);

    await tester.sendKeyEvent(LogicalKeyboardKey.shiftLeft);
    await tester.pump();

    expect(find.text(_question), findsOneWidget);
  }, variant: onWindows);

  testWidgets('a shortcut cancels, and still goes to who it is for', (
    tester,
  ) async {
    await _ask(tester);

    await tester.sendKeyDownEvent(LogicalKeyboardKey.altLeft);
    expect(find.text(_question), findsOneWidget);
    expect(await tester.sendKeyEvent(LogicalKeyboardKey.f4), isFalse);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.altLeft);
    await tester.pump();

    expect(find.text(_question), findsNothing);
    expect(find.text(_cancelled), findsOneWidget);
    expect(cardPart('task1'), findsOneWidget);
  }, variant: onWindows);

  testWidgets('holding d leaves the question open', (tester) async {
    final container = await pumpCursor(tester, selected: 'task1');

    await tester.sendKeyDownEvent(LogicalKeyboardKey.keyD, character: 'd');
    for (var repeat = 0; repeat < 5; repeat++) {
      final wasTaken = await tester.sendKeyRepeatEvent(
        LogicalKeyboardKey.keyD,
        character: 'd',
      );
      expect(wasTaken, isTrue);
      await tester.pump(const Duration(milliseconds: 33));
    }
    await tester.sendKeyUpEvent(LogicalKeyboardKey.keyD);

    expect(container.read(openLayerProvider), isA<DeleteQuestionLayer>());
  }, variant: onWindows);

  testWidgets('the mouse does not answer, and in the search s is a letter', (
    tester,
  ) async {
    await _ask(tester);

    await clickOn(tester, find.byType(EditableText));
    await tester.pump();
    expect(find.text(_question), findsOneWidget);
    expect(await pressCharacter(tester, 's'), isFalse);
    await writeText(tester, 's');
    await settleLayer(tester);

    expect(find.text(_question), findsOneWidget);
    expect(cardPart('task1'), findsOneWidget);
  }, variant: onWindows);

  testWidgets('with the focus on a button, Enter is of the button, and the '
      'form takes the place of the question', (tester) async {
    await _ask(tester);
    tester.container().read(newTaskFocusProvider).requestFocus();
    await tester.pump();

    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await settleLayer(tester);

    expect(formBox, findsOneWidget);
    expect(find.text(_question), findsNothing);
    expect(cardPart('task1'), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await settleLayer(tester);
    expect(formBox, findsNothing);
    expect(find.text(_question), findsNothing);
  }, variant: onWindows);
}
