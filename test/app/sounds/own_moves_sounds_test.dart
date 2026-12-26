import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/tasks/task_status.dart';
import 'package:terminasks/domain/views/app_view.dart';
import 'package:terminasks/ui/board/layer/open_layer_provider.dart';
import 'package:terminasks/ui/board/selection/selected_task_provider.dart';
import 'package:terminasks/ui/sound/app_sound.dart';

import '../../support/input/click_on.dart';
import '../../support/input/press_character.dart';
import '../../support/input/press_with_shift.dart';
import '../../support/motion/flying_cards.dart';
import '../../support/platform/on_windows.dart';
import '../../support/pump/pump_agenda_day.dart';
import '../../support/pump/pump_cards.dart';
import '../../support/pump/pump_columns.dart';
import '../../support/pump/pump_day.dart';
import '../../support/pump/pump_layers.dart';
import '../../support/pump/pump_task_form.dart';
import '../../support/pump/pump_view_switcher.dart';
import '../../support/sound/recorded_sounds.dart';
import '../../support/sound/test_moments.dart';
import '../../support/tasks/tasks_in_a_row.dart';

const LogicalKeyboardKey _escape = LogicalKeyboardKey.escape;

/// Clicks beside the box of the form, where it is dark.
Future<void> _clickOnGround(WidgetTester tester) {
  return tester.tapAt(besideTheBox, kind: PointerDeviceKind.mouse);
}

Future<void> _pressEnter(WidgetTester tester) {
  return tester.sendKeyEvent(LogicalKeyboardKey.enter);
}

Future<void> _delete(WidgetTester tester) async {
  await clickOn(tester, formPart('delete'));
  await settleLayer(tester);
  await clickOn(tester, formPart('deleteConfirm'));
}

void main() {
  late RecordedSounds sounds;

  setUp(() => sounds = RecordedSounds());

  /// The app with three cards to do and the cursor on `task1`.
  Future<ProviderContainer> pumpThreeCards(WidgetTester tester) async {
    final container = await pumpDay(
      tester,
      tasks: tasksInARow(TaskStatus.todo, 3),
      playSound: sounds.play,
    );
    container.read(selectedTaskProvider.notifier).select('task1');
    await tester.pump();
    return container;
  }

  for (final (name, giveUp) in <(String, MomentAct)>[
    ('the cross', (tester) => clickOn(tester, formPart('close'))),
    ('cancelar', (tester) => clickOn(tester, formPart('cancel'))),
    ('Esc', (tester) => tester.sendKeyEvent(_escape)),
    ('a click on the ground', _clickOnGround),
  ]) {
    testWidgets('who gives the form up by $name hears it close, and not the '
        'cursor that is back', (tester) async {
      final container = await pumpThreeCards(tester);
      await pressCharacter(tester, 'e');
      await settleLayer(tester);
      expect(sounds.asked, [AppSound.open]);

      await giveUp(tester);
      await waitUntilStill(tester);

      expect(sounds.asked, [AppSound.open, AppSound.close]);
      expect(container.read(selectedTaskProvider), 'task1');
    }, variant: onWindows);
  }

  for (final (name, finish) in <(String, MomentAct)>[
    ('saved', _pressEnter),
    ('deleted', _delete),
  ]) {
    testWidgets('the form of a task that is $name goes without the sound of '
        'who gives up', (tester) async {
      final container = await pumpThreeCards(tester);
      await pressCharacter(tester, 'e');
      await settleLayer(tester);
      sounds.clear();

      await finish(tester);
      await waitUntilStill(tester);

      expect(container.read(openLayerProvider), isNull);
      expect(formBox, findsNothing);
      expect(sounds.asked, isNot(contains(AppSound.close)));
      expect(sounds.asked, isNot(contains(AppSound.tick)));
    }, variant: onWindows);
  }

  testWidgets('deleting by the keyboard neither closes aloud nor is heard '
      'when the cursor goes to the next card', (tester) async {
    final container = await pumpThreeCards(tester);
    await pressCharacter(tester, 'd');
    await tester.pump();
    sounds.clear();

    await pressCharacter(tester, 's');
    await waitUntilStill(tester);

    expect(cardPart('task1'), findsNothing);
    expect(container.read(selectedTaskProvider), 'task2');
    expect(sounds.asked, isNot(contains(AppSound.close)));
    expect(sounds.asked, isNot(contains(AppSound.tick)));
  }, variant: onWindows);

  testWidgets('a card that is moved is selected where it lands, and that is '
      'not heard', (tester) async {
    final container = await pumpThreeCards(tester);

    await pressWithShift(tester, LogicalKeyboardKey.arrowRight);
    await waitUntilStill(tester);

    expectAllLanded(tester, container);
    expect(
      find.descendant(
        of: columnOf(TaskStatus.doing),
        matching: cardPart('task1'),
      ),
      findsOneWidget,
    );
    expect(container.read(selectedTaskProvider), 'task1');
    expect(sounds.asked, isNot(contains(AppSound.tick)));
  }, variant: onWindows);

  testWidgets('a card that is created comes in without the sound of the '
      'cursor, which stays where it was', (tester) async {
    final container = await pumpThreeCards(tester);
    await pressCharacter(tester, 'n');
    await settleLayer(tester);
    await writeText(tester, 'Comprar velas');

    await _pressEnter(tester);
    await waitUntilStill(tester);

    expect(cardTitles(tester), contains('Comprar velas'));
    expect(container.read(selectedTaskProvider), 'task1');
    expect(sounds.asked, isNot(contains(AppSound.tick)));
  }, variant: onWindows);

  testWidgets('another view takes the question away and is heard alone', (
    tester,
  ) async {
    final container = await pumpThreeCards(tester);
    await pressCharacter(tester, 'd');
    await tester.pump();
    sounds.clear();

    // The keys are of the question.
    await clickOn(tester, viewOption(AppView.agenda));
    await waitUntilStill(tester);

    expect(agendaPane, findsOneWidget);
    expect(container.read(openLayerProvider), isNull);
    expect(sounds.asked, [AppSound.navigate]);
  }, variant: onWindows);
}
