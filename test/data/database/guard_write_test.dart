import 'package:drift/drift.dart' show CouldNotRollBackException;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart' show SqlError;
import 'package:terminasks/data/database/guard_write.dart';
import 'package:terminasks/domain/shared/write_failure/write_failure.dart';

SqliteException _refusal(int code) {
  return SqliteException(extendedResultCode: code, message: 'refused');
}

void main() {
  Future<void> failWith(Object error) {
    return guardWrite<void>(() async => throw error);
  }

  test('gives what the write gives', () async {
    expect(await guardWrite(() async => 7), 7);
  });

  for (final (name, code, isDiskFull) in [
    ('a full disk', SqlError.SQLITE_FULL, true),
    ('a file in use', SqlError.SQLITE_BUSY, false),
    ('a broken rule', SqlError.SQLITE_CONSTRAINT, false),
  ]) {
    test('$name becomes a WriteFailure, with the error as cause', () async {
      final refusal = _refusal(code);

      await expectLater(
        failWith(refusal),
        throwsA(
          isA<WriteFailure>()
              .having((failure) => failure.isDiskFull, 'full', isDiskFull)
              .having((failure) => failure.cause, 'cause', same(refusal)),
        ),
      );
    });
  }

  test('keeps the failure of a write inside another', () async {
    final failure = WriteFailure(
      isDiskFull: true,
      cause: _refusal(SqlError.SQLITE_FULL),
    );

    await expectLater(failWith(failure), throwsA(same(failure)));
    await expectLater(
      failWith(
        CouldNotRollBackException(
          failure,
          StackTrace.empty,
          StateError('no transaction is active'),
        ),
      ),
      throwsA(same(failure)),
    );
  });

  for (final error in [
    StateError('closed'),
    const FormatException('not a day'),
  ]) {
    test('lets a ${error.runtimeType} show as it is', () async {
      await expectLater(failWith(error), throwsA(same(error)));
    });
  }
}
