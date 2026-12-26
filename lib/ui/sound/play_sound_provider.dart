import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/ui/sound/sound_on_provider.dart';
import 'package:terminasks/ui/sound/sound_player_provider.dart';

/// Plays a sound of the app, unless the person turned the sound off.
///
/// Who asks for a sound reads it as it happens, and never watches it.
final Provider<SoundPlayer> playSoundProvider = Provider((ref) {
  return (sound) {
    if (ref.read(soundOnProvider)) {
      ref.read(soundPlayerProvider)(sound);
    }
  };
});
