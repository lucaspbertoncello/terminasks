import 'package:flutter/painting.dart';
import 'package:terminasks/domain/tasks/task.dart';

/// Where a card flies to.
enum FlightKind {
  /// Its place in another column of the same day.
  toColumn,

  /// The tab of another day, or the button of the week that has it.
  toDay,
}

/// The copy of a card in the air. The card itself is not seen until the copy
/// lands: it is already in its new column or, when it goes to another day,
/// still in the place it leaves.
final class CardFlight {
  /// Creates the flight of the card of [task].
  const CardFlight({
    required this.id,
    required this.task,
    required this.isNarrow,
    required this.from,
    required this.kind,
    this.target,
    this.delay = Duration.zero,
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

  /// What the place where it lands is called; null in a flight to a column,
  /// which ends in the place of the card.
  final String? target;

  /// How long the copy waits over its card, already lifted, before it goes.
  final Duration delay;
}
