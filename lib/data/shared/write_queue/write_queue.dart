import 'package:terminasks/data/logs/report_error_provider.dart';

/// Runs the writes the screen asks for one after the other, in the order they
/// were asked.
final class WriteQueue {
  /// Creates an empty queue, which tells of each write that fails to `report`.
  WriteQueue({required this._report});

  final ReportError _report;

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
    // The error goes to who asked, through the result; here it is only told,
    // and the end is what counts.
    _last = result.then<void>((_) {}, onError: _report);
    return result;
  }
}
