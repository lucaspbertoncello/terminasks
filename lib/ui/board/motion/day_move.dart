/// A movement of the cards when another day opens. Two of them are never the
/// same one, whatever they say.
final class DayMove {
  /// Takes the cards of the day of before away. With [isLater], the new day
  /// comes after it.
  DayMove.away({required this.isLater})
    : isComing = false,
      delay = Duration.zero;

  /// Brings a card of the new day in, after a [delay].
  DayMove.into({required this.isLater, required this.delay}) : isComing = true;

  /// Whether the new day comes after the one of before.
  final bool isLater;

  /// Whether the card is of the new day.
  final bool isComing;

  /// What the card waits before it moves.
  final Duration delay;
}
