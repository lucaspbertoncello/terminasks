import 'package:flutter/painting.dart';
import 'package:terminasks/domain/tasks/task.dart';

/// Where a card flies to.
enum FlightKind {
  /// Its place in another column of the same day.
  toColumn,
}

/// The copy of a card in the air. The card itself is already in its new place,
/// where it is not seen until the copy lands.
final class CardFlight {
  /// Creates the flight of the card of [task].
  const CardFlight({
    required this.id,
    required this.task,
    required this.isNarrow,
    required this.from,
    required this.kind,
  });

  /// What tells it from another flight, also of the same task.
  final int id;

  /// The task as the copy shows it.
  final Task task;

  /// Whether the button of the copy has only an arrow.
  final bool isNarrow;

  /// Where the card was seen when it took off, in the window.
  final Rect from;

  /// Where it goes.
  final FlightKind kind;
}
