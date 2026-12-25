/// A write that the database refused: nothing of it was saved.
final class WriteFailure implements Exception {
  /// Creates the failure of a write that [cause] stopped.
  const WriteFailure({required this.isDiskFull, required this.cause});

  /// Whether there was no room on the disk.
  final bool isDiskFull;

  /// The error that stopped the write.
  final Object cause;

  @override
  String toString() => 'WriteFailure(isDiskFull: $isDiskFull, cause: $cause)';
}
