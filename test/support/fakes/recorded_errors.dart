/// The place of the log in the tests: it keeps in memory what was reported.
final class RecordedErrors {
  /// Each error reported, in order, with its stack.
  final List<(Object, StackTrace?)> all = [];

  /// Each error reported, in order.
  List<Object> get errors => [for (final (error, _) in all) error];

  /// Keeps [error] and its [stack].
  void report(Object error, StackTrace? stack) => all.add((error, stack));
}
