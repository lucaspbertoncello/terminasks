import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/backup/backup_refusal.dart';
import 'package:terminasks/domain/backup/bucket_failure.dart';
import 'package:terminasks/domain/backup/restore_failure.dart';

/// S3 said no because of [cause], with [code] when it is another one.
Matcher isRefused(RefusalCause cause, {String? code}) {
  return isA<BucketRefused>().having(
    (failure) => failure.refusal,
    'refusal',
    BackupRefusal(cause, code: code),
  );
}

/// There was no answer of S3.
final Matcher isUnreachable = isA<BucketUnreachable>();

/// The copy did not come because of [problem].
Matcher isNotFetched(RestoreProblem problem) {
  return isA<CopyNotFetched>().having(
    (failure) => failure.problem,
    'problem',
    problem,
  );
}
