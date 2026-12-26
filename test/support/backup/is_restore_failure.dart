import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/backup/restore_failure.dart';

/// A copy that was not restored because of [problem], with a [cause] behind it
/// that matches, when it is given.
Matcher isRestoreFailure(RestoreProblem problem, {Object? cause = anything}) {
  return isA<RestoreFailure>()
      .having((failure) => failure.problem, 'problem', problem)
      .having((failure) => failure.cause, 'cause', cause);
}
