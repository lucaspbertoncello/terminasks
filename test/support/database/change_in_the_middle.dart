import 'dart:async';

import 'package:drift/drift.dart' show QueryExecutor, QueryInterceptor;

/// Asks for a change once, as soon as a `SELECT` with [_marker] in it is
/// answered and before who reads gets its rows.
final class ChangeInTheMiddle extends QueryInterceptor {
  /// Creates the interceptor, with nothing to ask for yet.
  ChangeInTheMiddle(this._marker);

  final String _marker;

  /// The change, or null when it was already asked for. The rows wait for what
  /// it gives, which is not to be the change itself: that one may need the read
  /// to end.
  Future<void> Function()? ask;

  @override
  Future<List<Map<String, Object?>>> runSelect(
    QueryExecutor executor,
    String statement,
    List<Object?> args,
  ) async {
    final rows = await super.runSelect(executor, statement, args);
    final ask = this.ask;
    if (ask != null && statement.contains(_marker)) {
      this.ask = null;
      // In the zone of the read, drift would take it for a part of it.
      await Zone.root.run(ask);
    }
    return rows;
  }
}
