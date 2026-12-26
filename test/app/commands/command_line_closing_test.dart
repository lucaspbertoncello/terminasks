import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/board/focus/card_focus_provider.dart';
import 'package:terminasks/ui/board/layer/board_layer.dart';
import 'package:terminasks/ui/board/selection/selected_task_provider.dart';
import 'package:terminasks/ui/sound/app_sound.dart';
import 'package:terminasks/ui/tone/tone_provider.dart';

import '../../support/input/click_on.dart';
import '../../support/input/has_focus.dart';
import '../../support/input/is_with_frame.dart';
import '../../support/input/press_character.dart';
import '../../support/input/press_tone_key.dart';
import '../../support/input/show_tooltip.dart';
import '../../support/platform/on_windows.dart';
import '../../support/pump/pump_cards.dart';
import '../../support/pump/pump_command_line.dart';
import '../../support/pump/pump_day.dart';
import '../../support/pump/pump_layers.dart';
import '../../support/sound/recorded_sounds.dart';
import '../../support/tasks/sample_task.dart';

const LogicalKeyboardKey _enter = LogicalKeyboardKey.enter;
const LogicalKeyboardKey _escape = LogicalKeyboardKey.escape;

/// Chooses the card `t1` with the mouse, which gives it the focus.
Future<void> _choose(WidgetTester tester) async {
  await clickOn(tester, cardPart('t1', 'title'));
  await settleLayer(tester);
}

void main() {
  for (final (way, close) in <(String, Future<void> Function(WidgetTester))>[
    ('Enter', (tester) => tester.sendKeyEvent(_enter)),
    ('Esc', (tester) => tester.sendKeyEvent(_escape)),
    (
      'a click on nothing',
      (tester) => tester.tapAt(besideTheBox, kind: PointerDeviceKind.mouse),
    ),
    ('a click on a suggestion', (tester) => clickOn(tester, hintsBox)),
  ]) {
    testWidgets('it is heard when it opens, and $way closes it in silence', (
      tester,
    ) async {
      final sounds = RecordedSounds();
      await pumpDay(tester, playSound: sounds.play);

      await openCommandLine(tester);
      expect(commandLine, findsOne);
      expect(sounds.asked, [AppSound.open]);
      // It says something, in silence.
      await writeText(tester, 'tema');
      await close(tester);
      await settleLayer(tester);

      expect(commandLine, findsNothing);
      expect(hintsBox, findsNothing);
      expect(sounds.asked, [AppSound.open]);
    }, variant: onWindows);
  }

  for (final (name, key) in [('Enter', _enter), ('Esc', _escape)]) {
    testWidgets('$name gives the focus back to the chosen card, which stays '
        'chosen and where it is', (tester) async {
      final container = await pumpDay(tester, tasks: [sampleTask()]);
      await _choose(tester);
      await openCommandLine(tester);
      expect(hasFocus(tester, commandLine), isTrue);

      await tester.sendKeyEvent(key);
      await settleLayer(tester);

      expect(container.read(cardFocusProvider('t1')).hasPrimaryFocus, isTrue);
      expect(container.read(cardFocusProvider('t1')).isQuiet, isTrue);
      expect(container.read(selectedTaskProvider), 't1');
    }, variant: onWindows);

    testWidgets('with no card chosen, $name leaves the focus with the app, and '
        'the keys work', (tester) async {
      final container = await pumpDay(tester, tasks: [sampleTask()]);
      await openCommandLine(tester);

      await tester.sendKeyEvent(key);
      await settleLayer(tester);

      expect(isWithFrame(), isTrue);
      expect(await pressToneKey(tester), isTrue);
      expect(container.read(toneProvider), Tone.light);
    }, variant: onWindows);
  }

  testWidgets('the Enter that closed it, held down, does not open the card, '
      'and the next one does', (tester) async {
    await pumpDay(tester, tasks: [sampleTask()]);
    await _choose(tester);
    await openCommandLine(tester);

    await tester.sendKeyDownEvent(_enter);
    await settleLayer(tester);
    expect(hasFocus(tester, cardPart('t1')), isTrue);
    for (var repeat = 0; repeat < 3; repeat++) {
      await tester.sendKeyRepeatEvent(_enter);
      await settleLayer(tester);
    }
    await tester.sendKeyUpEvent(_enter);
    await settleLayer(tester);
    expect(formBox, findsNothing);

    await tester.sendKeyEvent(_enter);
    await settleLayer(tester);
    expect(formBox, findsOne);
  }, variant: onWindows);

  for (final button in ['toneButton', 'notesButton']) {
    testWidgets('one Esc closes it with the tooltip of $button in sight', (
      tester,
    ) async {
      await pumpDay(tester);
      await openCommandLine(tester);
      await showTooltip(tester, tester.getCenter(find.byKey(ValueKey(button))));
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.byType(RawTooltip), findsWidgets);
      expect(find.textContaining(RegExp(r' \([bc]\)$')), findsOne);

      await tester.sendKeyEvent(_escape);
      await settleLayer(tester);

      expect(commandLine, findsNothing);
    }, variant: onWindows);
  }

  testWidgets('what opens over it takes its place, and stays open', (
    tester,
  ) async {
    await pumpDay(tester);
    await openCommandLine(tester);

    layersOf(tester).open(const HelpLayer());
    await settleLayer(tester);

    expect(commandLine, findsNothing);
    expect(helpBox, findsOne);
  }, variant: onWindows);

  testWidgets('the keys of the board are letters while it is open', (
    tester,
  ) async {
    final container = await pumpDay(tester, tasks: [sampleTask()]);
    await _choose(tester);
    await openCommandLine(tester);

    for (final letter in ['n', 'x', 'd', 'c', '?', '/']) {
      expect(await pressCharacter(tester, letter), isFalse, reason: letter);
    }
    await settleLayer(tester);

    expect(formBox, findsNothing);
    expect(helpBox, findsNothing);
    expect(container.read(toneProvider), Tone.dark);
    expect(hasFocus(tester, commandLine), isTrue);
  }, variant: onWindows);
}
