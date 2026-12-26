import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/domain/settings/saved_sound.dart';
import 'package:terminasks/domain/settings/setting_key.dart';
import 'package:terminasks/ui/shared/setting_saver/setting_saver.dart';
import 'package:terminasks/ui/sound/app_sound.dart';
import 'package:terminasks/ui/sound/initial_sound_on_provider.dart';
import 'package:terminasks/ui/sound/play_sound_provider.dart';
import 'package:terminasks/ui/status_bar/status_message.dart';
import 'package:terminasks/ui/status_bar/status_message_provider.dart';

/// Whether the app plays its sounds now.
final NotifierProvider<SoundOnNotifier, bool> soundOnProvider =
    NotifierProvider(SoundOnNotifier.new);

/// Turns the sound on and off, and remembers it.
class SoundOnNotifier extends Notifier<bool> {
  static const Duration _notice = Duration(milliseconds: 1600);

  final SettingSaver _saver = SettingSaver(
    SettingKey.sound,
    failureText: 'não consegui salvar o som',
  );

  @override
  bool build() => ref.watch(initialSoundOnProvider);

  /// Turns the sound off when it is on, and on when it is off, as [turn] does.
  Future<void> toggle() => turn(isOn: !state);

  /// Turns the sound on or off, as [isOn] says, tells it and saves the choice,
  /// also when it is already so. Turned on, it is heard.
  ///
  /// It changes at once. When the choice cannot be saved, it stays and the
  /// status bar says so.
  Future<void> turn({required bool isOn}) async {
    state = isOn;
    if (isOn) {
      ref.read(playSoundProvider)(AppSound.soundOn);
    }
    ref
        .read(statusMessageProvider.notifier)
        .show(
          isOn ? 'som ligado' : 'som desligado',
          kind: StatusMessageKind.success,
          duration: _notice,
        );
    await _saver.save(ref, savedSound(isOn: isOn));
  }
}
