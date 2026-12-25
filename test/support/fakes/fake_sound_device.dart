import 'package:terminasks/app/sound/sound_device.dart';
import 'package:terminasks/ui/sound/app_sound.dart';

/// An output that makes no sound: it writes down, in [calls], what it was
/// asked.
final class FakeSoundDevice implements SoundDevice {
  /// Creates an output that takes the sounds, unless it [refuses] them.
  FakeSoundDevice({this.refuses = false});

  /// Whether the computer refuses what this output is asked to play.
  bool refuses;

  /// What it was asked, in order: the name of the sound, `stop` or `close`.
  final List<String> calls = [];

  /// Whether the last sound is still playing: only the test ends it.
  @override
  bool isPlaying = false;

  /// Whether it was closed. From then on, playing on it is an error.
  bool isClosed = false;

  @override
  bool play(AppSound sound) {
    if (isClosed || isPlaying) {
      throw StateError('This output cannot play $sound: $calls');
    }
    calls.add(sound.name);
    return isPlaying = !refuses;
  }

  @override
  void stop() {
    calls.add('stop');
    isPlaying = false;
  }

  @override
  void close() {
    if (isClosed) {
      throw StateError('This output was closed twice: $calls');
    }
    calls.add('close');
    isPlaying = false;
    isClosed = true;
  }
}
