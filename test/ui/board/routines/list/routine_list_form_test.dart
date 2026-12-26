import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/categories/category.dart';
import 'package:terminasks/domain/categories/category_color.dart';
import 'package:terminasks/ui/board/day/day_turning_provider.dart';
import 'package:terminasks/ui/board/layer/board_layer.dart';
import 'package:terminasks/ui/board/layer/open_layer_provider.dart';
import 'package:terminasks/ui/board/layer/task_form_target.dart';
import 'package:terminasks/ui/sound/app_sound.dart';

import '../../../../support/fakes/fake_day_turn.dart';
import '../../../../support/input/click_on.dart';
import '../../../../support/input/has_focus.dart';
import '../../../../support/platform/on_windows.dart';
import '../../../../support/pump/pump_cards.dart';
import '../../../../support/pump/pump_day.dart';
import '../../../../support/pump/pump_layers.dart';
import '../../../../support/pump/pump_routine_list.dart';
import '../../../../support/routines/sample_part.dart';
import '../../../../support/sound/recorded_sounds.dart';
import '../../../../support/tasks/sample_task.dart';

/// The category of the sample routine.
final Category _house = Category(
  id: 'c1',
  name: 'Casa',
  color: CategoryColor.green,
);

void main() {
  for (final (name, part, target) in <(String, Finder, TaskFormTarget)>[
    ('editar', routinePart('gym', 'edit'), const RoutineTarget('gym')),
    (
      '+ nova tarefa fixa',
      listPart('new'),
      const NewTaskTarget(isRepeated: true),
    ),
  ]) {
    testWidgets('$name gives place to the form, with one sound', (
      tester,
    ) async {
      final sounds = RecordedSounds();
      final container = await pumpRoutineListLayer(
        tester,
        playSound: sounds.play,
      );
      sounds.clear();

      await clickAndSettle(tester, part);

      expect(routineBox, findsNothing);
      final layer = container.read(openLayerProvider);
      expect(layer, isA<TaskFormLayer>());
      expect((layer! as TaskFormLayer).target, target);
      expect(sounds.asked, [AppSound.open]);
    }, variant: onWindows);
  }

  for (final (way, closings) in [('Esc', 1), ('the form it opened', 2)]) {
    testWidgets('closed by $way, the focus goes to the selected card', (
      tester,
    ) async {
      await pumpDay(
        tester,
        tasks: [sampleTask()],
        parts: [samplePart()],
        categories: [_house],
      );
      await clickOn(tester, cardPart('t1', 'title'));
      await settleLayer(tester);
      await openRoutineList(tester);
      expect(hasFocus(tester, cardPart('t1')), isFalse);
      if (closings == 2) {
        await clickAndSettle(tester, routinePart('r1', 'edit'));
      }

      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await settleLayer(tester);

      expect(backdrop, findsNothing);
      expect(hasFocus(tester, cardPart('t1')), isTrue);
    }, variant: onWindows);
  }

  testWidgets('while the day turns, `editar` opens no form, and the list '
      'stays without a sound', (tester) async {
    final sounds = RecordedSounds();
    await pumpDay(
      tester,
      parts: [samplePart()],
      categories: [_house],
      playSound: sounds.play,
      overrides: [dayTurningProvider.overrideWith(FakeDayTurn.new)],
    );
    await openRoutineList(tester);
    sounds.clear();

    await clickAndSettle(tester, routinePart('r1', 'edit'));

    expect(routineBox, findsOne);
    expect(sounds.asked, isEmpty);
  }, variant: onWindows);
}
