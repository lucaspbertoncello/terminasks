import 'package:terminasks/domain/backup/backup_refusal.dart';
import 'package:terminasks/domain/backup/restore_failure.dart';

/// Something that was asked of the bucket and did not happen.
sealed class BucketFailure implements Exception {
  const BucketFailure();
}

/// S3 said no.
final class BucketRefused extends BucketFailure {
  /// Creates the failure of a request with this [refusal].
  const BucketRefused(this.refusal);

  /// Why S3 said no.
  final BackupRefusal refusal;

  @override
  String toString() => 'BucketRefused($refusal)';
}

/// There was no network, no answer, or an answer that is not of S3.
final class BucketUnreachable extends BucketFailure {
  /// Creates the failure of a request that nobody answered.
  const BucketUnreachable();

  @override
  String toString() => 'BucketUnreachable()';
}

/// S3 answered, and the copy did not come.
final class CopyNotFetched extends BucketFailure {
  /// Creates the failure of a copy that is [RestoreProblem.gone] or
  /// [RestoreProblem.incomplete].
  const CopyNotFetched(this.problem);

  /// Why it did not come.
  final RestoreProblem problem;

  @override
  String toString() => 'CopyNotFetched(${problem.name})';
}
