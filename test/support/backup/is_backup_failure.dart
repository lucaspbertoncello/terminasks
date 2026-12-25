import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/backup/backup_failure.dart';

/// A copy that was not made because of [problem], and of [cause] when it is
/// given.
Matcher isBackupFailure(BackupProblem problem, {Matcher cause = anything}) {
  return isA<BackupFailure>()
      .having((failure) => failure.problem, 'problem', problem)
      .having((failure) => failure.cause, 'cause', cause);
}
