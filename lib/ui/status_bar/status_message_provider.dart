import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/ui/notice/announce_provider.dart';
import 'package:terminasks/ui/shared/motion/is_window_hidden.dart';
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

  // Whether something else takes the place of the messages on the bar.
  bool _isCovered = false;

  // What brings back the ones that wait, a moment after the bar is uncovered.
  Timer? _resume;

  /// Hears the window, but only since the first message that waited: [show]
  /// does not care whether it is seen.
  AppLifecycleListener? _lifecycle;

  @override
  StatusMessage? build() {
    ref.onDispose(() {
      _timer?.cancel();
      _resume?.cancel();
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
  /// One that [show], a hidden window or [cover] cuts short comes back, before
  /// the others, for the whole [duration].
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

  /// Holds the ones that wait while something else takes the place of the
  /// messages on the bar, until [uncover].
  void cover() {
    _isCovered = true;
    _hide();
  }

  /// The messages are seen again. The ones that wait come only a moment later:
  /// what was run from what covered the bar is told first, when it answers at
  /// once.
  void uncover() {
    _isCovered = false;
    if (_waiting.isNotEmpty) {
      _resume?.cancel();
      _resume = Timer(Duration.zero, _showNext);
    }
  }

  void _showNext() {
    final isUnseen = _isCovered || isWindowHidden();
    if (state != null || _waiting.isEmpty || isUnseen) {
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
