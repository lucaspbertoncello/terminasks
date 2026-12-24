import 'package:drift/drift.dart';
import 'package:drift/isolate.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/database/database_cause.dart';

const Object _cause = FormatException('the first error');

void main() {
  test('an error with no wrapper is its own cause', () {
    expect(databaseCause(_cause), same(_cause));
  });

  test('opens the wrapper of the other isolate', () {
    expect(databaseCause(const _Remote(_cause)), same(_cause));
  });

  test('opens the wrapper of a failed rollback, and not its second error', () {
    expect(databaseCause(_rollback(_cause)), same(_cause));
  });

  test('opens as many wrappers as there are, in any order', () {
    expect(
      databaseCause(_Remote(_rollback(const _Remote(_cause)))),
      same(_cause),
    );
    expect(
      databaseCause(_rollback(_Remote(_rollback(_rollback(_cause))))),
      same(_cause),
    );
  });
}

CouldNotRollBackException _rollback(Object cause) {
  return CouldNotRollBackException(
    cause,
    StackTrace.empty,
    StateError('no transaction is active'),
  );
}

/// What drift throws for an error of the other isolate. Its own constructor is
/// private.
final class _Remote implements DriftRemoteException {
  const _Remote(this.remoteCause);

  @override
  final Object remoteCause;

  @override
  StackTrace? get remoteStackTrace => null;
}
