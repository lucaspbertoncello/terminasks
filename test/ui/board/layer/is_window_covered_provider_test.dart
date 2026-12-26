import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/board/layer/board_layer.dart';
import 'package:terminasks/ui/board/layer/is_window_covered_provider.dart';
import 'package:terminasks/ui/board/layer/open_layer_provider.dart';
import 'package:terminasks/ui/board/layer/task_form_target.dart';
import 'package:terminasks/ui/sound/sound_player_provider.dart';

import '../../../support/sound/play_nothing.dart';
import '../../../support/tasks/sample_task.dart';

void main() {
  test('the window is covered while the form, the help or a panel is open, and '
      'not by what leaves the board alive', () {
    final container = ProviderContainer.test(
      overrides: [soundPlayerProvider.overrideWithValue(playNothing)],
    );
    expect(container.read(isWindowCoveredProvider), isFalse);

    for (final (layer, isCovered) in [
      (const TaskFormLayer(NewTaskTarget()), true),
      (const CommandLineLayer(), false),
      (const HelpLayer(), true),
      (const MonthCalendarLayer(), false),
      (const CategoriesLayer(), true),
      (DeleteQuestionLayer(sampleTask()), false),
      (const RoutineListLayer(), true),
      (const BackupsLayer(), true),
    ]) {
      container.read(openLayerProvider.notifier).open(layer);
      expect(
        container.read(isWindowCoveredProvider),
        isCovered,
        reason: '$layer',
      );
    }

    container.read(openLayerProvider.notifier).finish();
    expect(container.read(isWindowCoveredProvider), isFalse);
  });
}
