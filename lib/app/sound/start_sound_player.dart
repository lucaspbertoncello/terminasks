import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:terminasks/app/sound/command_sound_player.dart';
import 'package:terminasks/app/sound/load_sounds.dart';
import 'package:terminasks/app/sound/sound_directory.dart';
import 'package:terminasks/app/sound/sound_isolate.dart';
import 'package:terminasks/app/sound/windows_sound_device.dart';
import 'package:terminasks/ui/sound/sound_player_provider.dart';

/// Loads the sounds behind the app and gives who plays them.
///
/// Takes the values of `Platform.operatingSystem` and
/// `Platform.resolvedExecutable`. Whatever is asked before the sounds are
/// loaded is never played.
SoundPlayer startSoundPlayer({
  required String operatingSystem,
  required String executable,
}) {
  final directory = soundDirectory(
    operatingSystem: operatingSystem,
    executable: executable,
  );
  if (directory == null) {
    return _startWindowsPlayer();
  }
  return CommandSoundPlayer(
    commands: soundCommands[operatingSystem] ?? const [],
    directory: directory,
    start: Process.start,
  ).play;
}

SoundPlayer _startWindowsPlayer() {
  SoundPlayer? ready;
  Future<void> load() async {
    ready = await startSoundIsolate(
      await loadSounds(rootBundle),
      prepare: windowsSoundDevices,
    );
  }

  unawaited(load());
  return (sound) => ready?.call(sound);
}
