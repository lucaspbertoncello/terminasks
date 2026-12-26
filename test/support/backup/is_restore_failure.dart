import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/backup/restore_failure.dart';

/// A copy that was not restored because of [problem].
Matcher isRestoreFailure(RestoreProblem problem) {
  return isA<RestoreFailure>().having(
    (failure) => failure.problem,
    'problem',
    problem,
  );
}
