import 'dart:async';

import 'package:flutter/foundation.dart';

/// The tasks that were just completed, whose boxes pop.
class AgendaPops {
  /// Starts with none. Each time that one ends, [onEnd] is called.
  AgendaPops({required this.onEnd});

  /// Hears that a pop ended.
  final VoidCallback onEnd;

  final Map<String, Timer> _running = {};

  /// Whether the box of the task [id] pops.
  bool has(String id) => _running.containsKey(id);

  /// Makes the boxes of the tasks [ids] pop for [time].
  ///
  /// It has to end: an item is drawn again in another place, as when the week
  /// opens again, and one that is born popping would pop there.
  void start(Iterable<String> ids, {required Duration time}) {
    if (time == Duration.zero) {
      return;
    }
    for (final id in ids) {
      _running.remove(id)?.cancel();
      _running[id] = Timer(time, () {
        _running.remove(id);
        onEnd();
      });
    }
  }

  /// Ends every pop, without telling.
  void clear() {
    for (final timer in _running.values) {
      timer.cancel();
    }
    _running.clear();
  }
}
