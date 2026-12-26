import 'package:flutter/foundation.dart';

/// The way of a late card from the tab of its new day to its place. Two of them
/// are never the same one, whatever they say.
final class ArrivalMove {
  /// Creates the way of a card.
  ArrivalMove({required this.from, required this.delay, required this.onLand});

  /// What the place it comes from is called.
  final String from;

  /// What the card waits, unseen, before it comes.
  final Duration delay;

  /// Tells that the card is in its place, or that it went away before. It is
  /// never told while the screen is being built.
  final VoidCallback onLand;
}
