import 'package:flutter_test/flutter_test.dart';

import '../../support/sound/sound_moments.dart';
import '../../support/sound/steps/agenda_steps.dart';
import '../../support/sound/steps/agenda_task_steps.dart';
import '../../support/sound/steps/board_steps.dart';
import '../../support/sound/steps/category_steps.dart';
import '../../support/sound/steps/command_steps.dart';
import '../../support/sound/steps/day_turn_steps.dart';
import '../../support/sound/steps/drag_steps.dart';
import '../../support/sound/steps/filter_steps.dart';
import '../../support/sound/steps/form_steps.dart';
import '../../support/sound/steps/heatmap_steps.dart';
import '../../support/sound/steps/note_steps.dart';
import '../../support/sound/steps/routine_list_steps.dart';
import '../../support/sound/steps/sound_steps.dart';
import '../../support/sound/steps/task_steps.dart';
import '../../support/sound/test_moments.dart';

/// The moments of each group that the app is compared with, one by one.
final Map<String, List<MomentSteps>> _compared = {
  'board': [
    boardSteps,
    boardStepsInARow,
    dayStepsInARow,
    taskStepsInARow,
    awayTaskStepsInARow,
  ],
  'drag': [dragStepsInARow],
  'form': [newFormStepsInARow, taskFormStepsInARow, fixedFormSteps],
  'filters': [filterSteps, filterStepsInARow],
  'notes': [noteListStepsInARow, notePageStepsInARow],
  'agenda': [agendaSteps, agendaTaskStepsInARow],
  'dayTurn': [dayTurnSteps],
  'sound': [soundSteps],
  'command': [commandStepsInARow, commandSteps],
  'panels': [categoryStepsInARow, routineListSteps],
  'heatmap': [heatmapStepsInARow],
};

/// The ones that are not compared as they were measured.
const Map<String, List<String>> _apart = {
  // How many jumps are heard depends on how many times the mouse stops along
  // the way: `agenda_drag_sounds_test.dart` counts them.
  'agenda': ['agendaDragHour', 'agendaStretch'],
};

void main() {
  test('every group that was measured is compared', () {
    expect(_compared.keys, unorderedEquals(soundGroups()));
  });

  for (final MapEntry(key: group, value: tables) in _compared.entries) {
    test('every moment of $group is compared, once', () {
      expect([
        for (final steps in tables) ...steps.keys,
        ...?_apart[group],
      ], unorderedEquals(soundMoments(group).keys));
    });
  }
}
