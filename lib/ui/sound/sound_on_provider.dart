import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/ui/sound/initial_sound_on_provider.dart';

/// Whether the app plays its sounds now.
final NotifierProvider<SoundOnNotifier, bool> soundOnProvider =
    NotifierProvider(SoundOnNotifier.new);

/// Holds whether the sound is on.
class SoundOnNotifier extends Notifier<bool> {
  @override
  bool build() => ref.watch(initialSoundOnProvider);

  /// Puts the sound on or off, as [isOn] says, and does nothing else. The person
  /// turns it through `SoundActions`.
  void put({required bool isOn}) => state = isOn;
}
