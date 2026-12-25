/// Runs the writes the screen asks for one after the other, in the order they
/// were asked.
final class WriteQueue {
  Future<void> _last = Future.value();

  /// Done when every write asked until now has ended, saved or not.
  ///
  /// It is never an error, and a write asked later does not hold it.
  Future<void> get settled => _last;

  /// Runs [write] after the ones asked before, and gives what it gives.
  ///
  /// One that fails does not hold the next. Never ask for a write from inside
  /// another: the two would wait for each other.
  Future<T> run<T>(Future<T> Function() write) {
    final result = _last.then((_) => write());
    // The error goes to who asked, through the result; here only the end
    // counts.
    _last = result.then<void>((_) {}, onError: (Object _) {});
    return result;
  }
}
