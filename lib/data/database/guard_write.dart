import 'package:sqlite3/sqlite3.dart';
import 'package:terminasks/data/database/database_cause.dart';
import 'package:terminasks/domain/shared/write_failure/write_failure.dart';

/// Runs [write], and turns a refusal of the database into a [WriteFailure].
///
/// Any other error is a mistake in the code, and goes on as it is. A guarded
/// write may be part of a larger one: its failure stays the same.
Future<T> guardWrite<T>(Future<T> Function() write) async {
  try {
    return await write();
  } on Exception catch (error, stackTrace) {
    final failure = switch (databaseCause(error)) {
      final WriteFailure inner => inner,
      final SqliteException refusal => WriteFailure(
        isDiskFull: refusal.resultCode == SqlError.SQLITE_FULL,
        cause: refusal,
      ),
      _ => error,
    };
    Error.throwWithStackTrace(failure, stackTrace);
  }
}
