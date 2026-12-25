import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/data/settings/settings_repository_provider.dart';
import 'package:terminasks/data/shared/write_queue/write_queue_provider.dart';
import 'package:terminasks/domain/settings/setting_key.dart';
import 'package:terminasks/ui/status_bar/status_message.dart';
import 'package:terminasks/ui/status_bar/status_message_provider.dart';

/// Saves one preference each time it changes on screen.
///
/// Whoever holds the preference keeps one saver, which knows its last save.
final class SettingSaver {
  /// Creates the saver of [_key], which says [_failureText] on the status bar
  /// when it cannot save.
  SettingSaver(this._key, {required this._failureText});

  final SettingKey _key;
  final String _failureText;

  int _saves = 0;

  /// Saves [value] after the writes asked before.
  ///
  /// A refused save is told on the status bar, unless a newer one is already on
  /// its way: only the last one matters.
  Future<void> save(Ref ref, String value) async {
    // Read outside the try: a mistake in the wiring is not a failed save.
    final messages = ref.read(statusMessageProvider.notifier);
    final settings = ref.read(settingsRepositoryProvider);
    final queue = ref.read(writeQueueProvider);
    final save = ++_saves;
    try {
      await queue.run(() => settings.write(_key, value));
    } on Exception {
      if (save == _saves) {
        messages.show(_failureText, kind: StatusMessageKind.failure);
      }
    }
  }
}
