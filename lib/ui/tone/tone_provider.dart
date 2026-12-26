import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/domain/settings/setting_key.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/shared/setting_saver/setting_saver.dart';
import 'package:terminasks/ui/sound/app_sound.dart';
import 'package:terminasks/ui/sound/play_sound_provider.dart';
import 'package:terminasks/ui/status_bar/brief_notice.dart';
import 'package:terminasks/ui/status_bar/status_message.dart';
import 'package:terminasks/ui/status_bar/status_message_provider.dart';
import 'package:terminasks/ui/tone/initial_tone_provider.dart';

/// Whether the app is dark or light now.
final NotifierProvider<ToneNotifier, Tone> toneProvider = NotifierProvider(
  ToneNotifier.new,
);

/// Changes the tone and remembers it.
class ToneNotifier extends Notifier<Tone> {
  final SettingSaver _saver = SettingSaver(
    SettingKey.mode,
    failureText: 'não consegui salvar o modo',
  );

  @override
  Tone build() => ref.watch(initialToneProvider);

  /// Turns dark into light and back, as [use] does.
  Future<void> toggle() => use(state.opposite);

  /// Puts the app in [tone], says so and saves the choice, also when it is the
  /// one already in use.
  ///
  /// The screen changes at once. When the choice cannot be saved, it stays in
  /// the new tone and the status bar says so, unless a newer choice is already
  /// on its way: only the last one matters.
  Future<void> use(Tone tone) async {
    state = tone;
    ref.read(playSoundProvider)(AppSound.navigate);
    ref
        .read(statusMessageProvider.notifier)
        .show(
          'modo ${tone.label}',
          kind: StatusMessageKind.success,
          duration: briefNotice,
        );
    await _saver.save(ref, tone.code);
  }
}
