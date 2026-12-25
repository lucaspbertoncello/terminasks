import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/ui/notice/announce_provider.dart';

/// A notice that floats over the app. The [id] tells it from another one with
/// the same [text].
typedef Toast = ({int id, String text});

/// The toasts on screen, the oldest first.
final NotifierProvider<ToastNotifier, List<Toast>> toastProvider =
    NotifierProvider(ToastNotifier.new);

/// Shows toasts, tells them to the screen reader and takes them away in time.
class ToastNotifier extends Notifier<List<Toast>> {
  static const Duration _duration = Duration(seconds: 3);

  final Map<int, Timer> _timers = {};
  int _lastId = 0;

  @override
  List<Toast> build() {
    ref.onDispose(() {
      for (final timer in _timers.values) {
        timer.cancel();
      }
    });
    return const [];
  }

  /// Shows [text] along with the toasts already there.
  void show(String text) {
    final id = ++_lastId;
    state = [...state, (id: id, text: text)];
    _timers[id] = Timer(_duration, () => _remove(id));
    ref.read(announceProvider)(text);
  }

  void _remove(int id) {
    _timers.remove(id);
    state = state.where((toast) => toast.id != id).toList();
  }
}
