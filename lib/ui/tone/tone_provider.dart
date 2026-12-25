import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/data/settings/settings_repository_provider.dart';
import 'package:terminasks/data/shared/write_queue/write_queue_provider.dart';
import 'package:terminasks/domain/settings/setting_key.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/status_bar/status_message.dart';
import 'package:terminasks/ui/status_bar/status_message_provider.dart';
import 'package:terminasks/ui/tone/initial_tone_provider.dart';

/// Whether the app is dark or light now.
final NotifierProvider<ToneNotifier, Tone> toneProvider = NotifierProvider(
  ToneNotifier.new,
);

/// Changes the tone and remembers it.
class ToneNotifier extends Notifier<Tone> {
  static const Duration _noticeDuration = Duration(milliseconds: 1400);

  int _saves = 0;

  @override
  Tone build() => ref.watch(initialToneProvider);

  /// Turns dark into light and back, says so and saves the choice.
  ///
  /// The screen changes at once. When the choice cannot be saved, it stays in
  /// the new tone and the status bar says so, unless a newer choice is already
  /// on its way: only the last one matters.
  Future<void> toggle() async {
    final tone = state.opposite;
    state = tone;
    final messages = ref.read(statusMessageProvider.notifier)
      ..show(
        'modo ${tone.label}',
        kind: StatusMessageKind.success,
        duration: _noticeDuration,
      );
    // Read outside the try: a mistake in the wiring is not a failed save.
    final settings = ref.read(settingsRepositoryProvider);
    final queue = ref.read(writeQueueProvider);
    final save = ++_saves;
    try {
      await queue.run(() => settings.write(SettingKey.mode, tone.code));
    } on Exception {
      if (save == _saves) {
        messages.show(
          'não consegui salvar o modo',
          kind: StatusMessageKind.failure,
        );
      }
    }
  }
}
