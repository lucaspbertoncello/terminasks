import 'package:drift/drift.dart' show QueryExecutor, QueryInterceptor;

/// A `SELECT` and the rows it gave.
typedef RecordedRead = ({String statement, List<Map<String, Object?>> rows});

/// Keeps every `SELECT` that the database answers.
final class RecordedReads extends QueryInterceptor {
  /// What was read, in order.
  final List<RecordedRead> all = [];

  /// How many rows each reading of [table] brought, in order.
  List<int> countsOf(String table) {
    return [
      for (final read in all)
        if (read.statement.contains('"$table"')) read.rows.length,
    ];
  }

  @override
  Future<List<Map<String, Object?>>> runSelect(
    QueryExecutor executor,
    String statement,
    List<Object?> args,
  ) async {
    final rows = await super.runSelect(executor, statement, args);
    all.add((statement: statement, rows: rows));
    return rows;
  }
}
