import 'package:terminasks/ui/sound/app_sound.dart';

/// An output of the computer, which plays one thing at a time.
abstract interface class SoundDevice {
  /// Whether the last sound has not ended yet.
  bool get isPlaying;

  /// Starts [sound] and does not wait for it. False when the computer refused.
  ///
  /// A sound without samples gives true and plays nothing.
  bool play(AppSound sound);

  /// Cuts what is playing.
  void stop();

  /// Gives the output back to the computer: nothing else plays on it.
  void close();
}

/// Opens an output, or gives null when the computer has none.
typedef SoundDeviceOpener = SoundDevice? Function();
