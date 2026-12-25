import 'package:drift/drift.dart' show QueryExecutor, QueryInterceptor;

/// Keeps quiet the end of a read that the database did not live to hear of.
///
/// A read that has the database to itself says when it ends, and drift does not
/// wait for the answer. When the database closes before it, the answer never
/// comes: the error would go to nobody, and to the log as a failure.
final class LateReadEnds extends QueryInterceptor {
  // The ones that have the database to themselves, and did not end yet.
  final Set<QueryExecutor> _reads = {};
  bool _isClosed = false;

  @override
  QueryExecutor beginExclusive(QueryExecutor parent) {
    final read = super.beginExclusive(parent);
    _reads.add(read);
    return read;
  }

  @override
  Future<void> close(QueryExecutor inner) {
    if (_reads.remove(inner)) {
      return super.close(inner).onError((_, _) {}, test: (_) => _isClosed);
    }
    _isClosed = true;
    return super.close(inner);
  }
}
