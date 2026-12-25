import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/ui/notice/announce_provider.dart';
import 'package:terminasks/ui/status_bar/status_message.dart';

/// The message on the status bar, or null when there is none.
final NotifierProvider<StatusMessageNotifier, StatusMessage?>
statusMessageProvider = NotifierProvider(StatusMessageNotifier.new);

/// A message that waits for its turn, and how long it stays then.
typedef _Waiting = ({StatusMessage message, Duration duration});

/// Puts messages on the status bar, tells them to the screen reader and takes
/// them away in time.
class StatusMessageNotifier extends Notifier<StatusMessage?> {
  static const Duration _usualDuration = Duration(milliseconds: 2600);

  Timer? _timer;

  /// The ones still to be shown, in order.
  final List<_Waiting> _waiting = [];

  /// The one on the bar, when it is one that waits for its turn.
  _Waiting? _shown;

  /// Hears the window, but only since the first message that waited: [show]
  /// does not care whether it is seen.
  AppLifecycleListener? _lifecycle;

  @override
  StatusMessage? build() {
    ref.onDispose(() {
      _timer?.cancel();
      _lifecycle?.dispose();
    });
    return null;
  }

  /// Shows [text] in place of the message before. It leaves after [duration].
  void show(
    String text, {
    StatusMessageKind kind = StatusMessageKind.info,
    Duration duration = _usualDuration,
  }) {
    _putBack();
    _present(StatusMessage(text, kind: kind), duration);
  }

  /// Shows [text] once the bar is free, for what is born by itself: it waits
  /// for the message on the bar to leave, and for the ones that came before it.
  ///
  /// One that [show] or a hidden window cuts short comes back, before the
  /// others, for the whole [duration]. The question of whether to delete a task
  /// only covers it: its time goes on meanwhile.
  void showWhenFree(
    String text, {
    StatusMessageKind kind = StatusMessageKind.info,
    Duration duration = _usualDuration,
  }) {
    _lifecycle ??= AppLifecycleListener(onHide: _hide, onShow: _showNext);
    _waiting.add((
      message: StatusMessage(text, kind: kind),
      duration: duration,
    ));
    _showNext();
  }

  void _showNext() {
    if (state != null || _waiting.isEmpty || _isWindowHidden) {
      return;
    }
    final next = _shown = _waiting.removeAt(0);
    _present(next.message, next.duration);
  }

  void _present(StatusMessage message, Duration duration) {
    _timer?.cancel();
    state = message;
    _timer = Timer(duration, _leave);
    ref.read(announceProvider)(message.text);
  }

  void _leave() {
    _shown = null;
    state = null;
    _showNext();
  }

  void _hide() {
    if (_shown != null) {
      _putBack();
      _timer?.cancel();
      state = null;
    }
  }

  /// Puts the one on the bar ahead of the ones that wait, if it is one of them.
  void _putBack() {
    if (_shown case final shown?) {
      _waiting.insert(0, shown);
      _shown = null;
    }
  }
}

bool get _isWindowHidden =>
    WidgetsBinding.instance.lifecycleState == AppLifecycleState.hidden;
