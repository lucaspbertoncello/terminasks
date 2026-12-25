import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/ui/notice/announce_provider.dart';
import 'package:terminasks/ui/status_bar/status_message.dart';

/// The message on the status bar, or null when there is none.
final NotifierProvider<StatusMessageNotifier, StatusMessage?>
statusMessageProvider = NotifierProvider(StatusMessageNotifier.new);

/// Puts messages on the status bar, tells them to the screen reader and takes
/// them away in time.
class StatusMessageNotifier extends Notifier<StatusMessage?> {
  static const Duration _usualDuration = Duration(milliseconds: 2600);

  Timer? _timer;

  @override
  StatusMessage? build() {
    ref.onDispose(() => _timer?.cancel());
    return null;
  }

  /// Shows [text] in place of the message before. It leaves after [duration].
  void show(
    String text, {
    StatusMessageKind kind = StatusMessageKind.info,
    Duration duration = _usualDuration,
  }) {
    _timer?.cancel();
    state = StatusMessage(text, kind: kind);
    _timer = Timer(duration, () => state = null);
    ref.read(announceProvider)(text);
  }
}
