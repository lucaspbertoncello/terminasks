import 'dart:async';

import 'package:flutter/painting.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/domain/tasks/task.dart';
import 'package:terminasks/ui/board/motion/card_flight.dart';

/// The flights in the air, at most one of each task.
final NotifierProvider<CardFlightsNotifier, List<CardFlight>>
cardFlightsProvider = NotifierProvider(CardFlightsNotifier.new);

/// Takes the cards off and lands them.
class CardFlightsNotifier extends Notifier<List<CardFlight>> {
  int _lastId = 0;

  // Who waits for the end of each flight, by its id.
  final Map<int, Completer<bool>> _ends = {};

  @override
  List<CardFlight> build() => const [];

  /// Takes a copy of the card of [task] off, as it is seen in [from], to the
  /// place called [target] or, without one, to the place of the card. It only
  /// goes after a [delay], and until then it is seen in [from].
  ///
  /// Gives true once it lands, and false when it is dropped or another flight
  /// of the task takes its place.
  Future<bool> fly({
    required Task task,
    required bool isNarrow,
    required Rect from,
    required FlightKind kind,
    String? target,
    Duration delay = Duration.zero,
  }) {
    final flight = CardFlight(
      id: ++_lastId,
      task: task,
      isNarrow: isNarrow,
      from: from,
      kind: kind,
      target: target,
      delay: delay,
    );
    final end = _ends[flight.id] = Completer<bool>();
    final before = state;
    state = [
      for (final other in before)
        if (other.task.id != task.id) other,
      flight,
    ];
    _tellGone(before);
    return end.future;
  }

  /// The copy of the flight [id] got to its place.
  void land(int id) {
    _ends.remove(id)?.complete(true);
    _keep((flight) => flight.id != id);
  }

  /// Takes away at once the copy of the task [taskId], when it has one.
  void drop(String taskId) => _keep((flight) => flight.task.id != taskId);

  /// Takes every copy away at once. It does nothing when the app is gone.
  void dropAll() {
    if (ref.mounted) {
      _keep((_) => false);
    }
  }

  void _keep(bool Function(CardFlight flight) stays) {
    final before = state;
    final kept = before.where(stays).toList();
    if (kept.length < before.length) {
      state = kept;
      _tellGone(before);
    }
  }

  /// Tells who waits for the flights of [before] that are not in the air
  /// anymore.
  void _tellGone(List<CardFlight> before) {
    for (final flight in before) {
      if (!state.contains(flight)) {
        _ends.remove(flight.id)?.complete(false);
      }
    }
  }
}
