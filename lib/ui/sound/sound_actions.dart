import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/domain/settings/saved_sound.dart';
import 'package:terminasks/domain/settings/setting_key.dart';
import 'package:terminasks/ui/shared/setting_saver/setting_saver.dart';
import 'package:terminasks/ui/sound/app_sound.dart';
import 'package:terminasks/ui/sound/play_sound_provider.dart';
import 'package:terminasks/ui/sound/sound_on_provider.dart';
import 'package:terminasks/ui/status_bar/brief_notice.dart';
import 'package:terminasks/ui/status_bar/status_message.dart';
import 'package:terminasks/ui/status_bar/status_message_provider.dart';

/// Turns the sound on and off, and remembers it.
class SoundActions {
  /// Creates the actions over the providers of the app.
  SoundActions(this._ref);

  final Ref _ref;

  final SettingSaver _saver = SettingSaver(
    SettingKey.sound,
    failureText: 'não consegui salvar o som',
  );

  /// Turns the sound off when it is on, and on when it is off, as [turn] does.
  Future<void> toggle() => turn(isOn: !_ref.read(soundOnProvider));

  /// Turns the sound on or off, as [isOn] says, tells it and saves the choice,
  /// also when it is already so. Turned on, it is heard.
  ///
  /// It changes at once. When the choice cannot be saved, it stays and the
  /// status bar says so.
  Future<void> turn({required bool isOn}) async {
    _ref.read(soundOnProvider.notifier).put(isOn: isOn);
    if (isOn) {
      _ref.read(playSoundProvider)(AppSound.soundOn);
    }
    _ref
        .read(statusMessageProvider.notifier)
        .show(
          isOn ? 'som ligado' : 'som desligado',
          kind: StatusMessageKind.success,
          duration: choiceNotice,
        );
    await _saver.save(_ref, savedSound(isOn: isOn));
  }
}
