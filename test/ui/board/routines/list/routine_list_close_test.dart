import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/board/actions/routine_actions_provider.dart';
import 'package:terminasks/ui/board/layer/board_layer.dart';
import 'package:terminasks/ui/board/layer/open_layer_provider.dart';
import 'package:terminasks/ui/sound/app_sound.dart';

import '../../../../support/input/has_focus.dart';
import '../../../../support/platform/on_windows.dart';
import '../../../../support/pump/pump_layers.dart';
import '../../../../support/pump/pump_routine_list.dart';
import '../../../../support/pump/pump_until_done.dart';
import '../../../../support/sound/recorded_sounds.dart';

Future<void> _escape(WidgetTester tester) async {
  await tester.sendKeyEvent(LogicalKeyboardKey.escape);
  await settleLayer(tester);
}

void main() {
  testWidgets('the question goes when its routine stops by another way, and '
      'one Esc closes the list', (tester) async {
    final sounds = RecordedSounds();
    final container = await pumpRoutineListLayer(
      tester,
      playSound: sounds.play,
    );
    await clickAndSettle(tester, routinePart('gym', 'stop'));

    await pumpUntilDone(
      tester,
      () => container.read(routineActionsProvider).stopFromList('gym'),
    );
    await settleLayer(tester);

    expect(listPart('question'), findsNothing);
    expect(listPart('routine:gym'), findsNothing);

    sounds.clear();
    await _escape(tester);
    expect(routineBox, findsNothing);
    expect(sounds.asked, [AppSound.close]);
  }, variant: onWindows);

  for (final (blank, part) in [
    (
      'the words of the question',
      find.descendant(
        of: routinePart('gym', 'question'),
        matching: find.text('parar de repetir?'),
      ),
    ),
    ('`esc fecha`', listPart('close')),
  ]) {
    testWidgets('after a click on $blank, Esc still cancels the question '
        'alone, and the next one closes the list', (tester) async {
      final sounds = RecordedSounds();
      await pumpRoutineListLayer(tester, playSound: sounds.play);
      await clickAndSettle(tester, routinePart('gym', 'stop'));
      sounds.clear();

      await clickAndSettle(tester, part);
      expect(routinePart('gym', 'question'), findsOne);
      await _escape(tester);

      expect(routineBox, findsOne);
      expect(listPart('question'), findsNothing);
      expect(hasFocus(tester, routinePart('gym', 'stop')), isTrue);
      expect(sounds.asked, isEmpty);

      await _escape(tester);
      expect(routineBox, findsNothing);
      expect(sounds.asked, [AppSound.close]);
    }, variant: onWindows);
  }

  testWidgets('a held Esc cancels the question and no more; the next one '
      'closes the list', (tester) async {
    final sounds = RecordedSounds();
    await pumpRoutineListLayer(tester, playSound: sounds.play);
    await clickAndSettle(tester, routinePart('gym', 'stop'));
    sounds.clear();

    await tester.sendKeyDownEvent(LogicalKeyboardKey.escape);
    await tester.pump();
    await tester.sendKeyRepeatEvent(LogicalKeyboardKey.escape);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.escape);
    await settleLayer(tester);

    expect(routineBox, findsOne);
    expect(listPart('question'), findsNothing);
    expect(sounds.asked, isEmpty);

    await _escape(tester);
    expect(routineBox, findsNothing);
    expect(sounds.asked, [AppSound.close]);
  }, variant: onWindows);

  testWidgets('a click on the ground closes it, also with the question open', (
    tester,
  ) async {
    final container = await pumpRoutineListLayer(tester);
    await clickAndSettle(tester, routinePart('gym', 'stop'));

    await tester.tapAt(besideTheBox, kind: PointerDeviceKind.mouse);
    await settleLayer(tester);

    expect(routineBox, findsNothing);
    expect(container.read(openLayerProvider), isNull);
  }, variant: onWindows);

  testWidgets('the keys of the board do nothing under it', (tester) async {
    final ProviderContainer container = await pumpRoutineListLayer(tester);

    await tester.sendKeyEvent(LogicalKeyboardKey.keyN, character: 'n');
    await settleLayer(tester);

    expect(container.read(openLayerProvider), const RoutineListLayer());
  }, variant: onWindows);
}
