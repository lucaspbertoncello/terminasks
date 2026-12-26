import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/shared/new_id/new_id_provider.dart';
import 'package:terminasks/domain/board/board_filter.dart';
import 'package:terminasks/domain/tasks/task_draft.dart';
import 'package:terminasks/domain/views/app_view.dart';
import 'package:terminasks/ui/board/command/create_from_command.dart';
import 'package:terminasks/ui/board/selection/arriving_card_provider.dart';
import 'package:terminasks/ui/board/selection/selected_task_provider.dart';
import 'package:terminasks/ui/sound/sound_player_provider.dart';
import 'package:terminasks/ui/views/initial_view_provider.dart';

import '../sound/recorded_sounds.dart';
import '../tasks/sample_task.dart';
import 'actions_scene.dart';
import 'board_container.dart';

// Who runs a command has the `Ref` of a provider.
final Provider<Ref> _refProvider = Provider((ref) => ref);

/// Creates the task that [draft] asks for in [scene], as a command does.
Future<void> createByCommand(ActionsScene scene, TaskDraft draft) {
  return createFromCommand(scene.container.read(_refProvider), draft);
}

/// The app in [view] with the task `t1`, which is selected, ready for a command
/// that creates the task `new`. The sounds go to [sounds].
Future<ActionsScene> createByCommandScene(
  AppView view, {
  required RecordedSounds sounds,
  BoardFilter filter = BoardFilter.empty,
}) async {
  final scene = await ActionsScene.of(
    [sampleTask()],
    filter: filter,
    overrides: [
      newIdProvider.overrideWithValue(() => 'new'),
      initialViewProvider.overrideWithValue(view),
      soundPlayerProvider.overrideWithValue(sounds.play),
    ],
  );
  await boardLoaded(scene.container);
  scene.container.read(selectedTaskProvider.notifier).select('t1');
  return scene;
}

/// Expects [selected] to be the selected task, and [arriving] the one whose card
/// is waited for.
void expectChosen(
  ActionsScene scene, {
  required String? selected,
  required String? arriving,
}) {
  expect(scene.container.read(selectedTaskProvider), selected);
  expect(scene.container.read(arrivingCardProvider), arriving);
}
