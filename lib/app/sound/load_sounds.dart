import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:terminasks/app/sound/sound_directory.dart';
import 'package:terminasks/app/sound/wav_samples.dart';
import 'package:terminasks/ui/sound/app_sound.dart';

/// Reads the samples of each sound in [bundle].
///
/// One that is missing, or that [wavSamples] refuses, stays out: only that one
/// is silent.
Future<Map<AppSound, Uint8List>> loadSounds(AssetBundle bundle) async {
  return {
    for (final sound in AppSound.values)
      sound: ?await _samplesOf(sound, bundle),
  };
}

Future<Uint8List?> _samplesOf(AppSound sound, AssetBundle bundle) async {
  try {
    final file = await bundle.load(soundFile(soundAssets, sound));
    return wavSamples(Uint8List.sublistView(file));
  } on FlutterError {
    return null;
  } on FormatException {
    return null;
  }
}
