import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:terminasks/data/settings/settings_repository_provider.dart';
import 'package:terminasks/ui/sound/sound_player_provider.dart';

import '../fakes/fake_settings_repository.dart';
import '../sound/play_nothing.dart';
import '../tasks/sample_task.dart';
import 'board_container.dart';

/// The providers of the app on the board, with one task, and what is saved. The
/// sounds go to [playSound].
Future<(ProviderContainer, FakeSettingsRepository)> boardWithSettings({
  SoundPlayer playSound = playNothing,
  List<Override> overrides = const [],
}) async {
  final settings = FakeSettingsRepository();
  final container = await boardContainer(
    tasks: [sampleTask()],
    overrides: [
      settingsRepositoryProvider.overrideWithValue(settings),
      soundPlayerProvider.overrideWithValue(playSound),
      ...overrides,
    ],
  );
  await boardLoaded(container);
  return (container, settings);
}
