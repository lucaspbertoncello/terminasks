import 'package:terminasks/domain/backup/backup_failure.dart';
import 'package:terminasks/domain/backup/bucket_failure.dart';
import 'package:terminasks/domain/backup/restore_failure.dart';

/// Why a copy was not restored, for its line, or null when nobody foresaw it.
String? restoreReasonOf(Exception failure) => switch (failure) {
  RestoreFailure(:final problem) ||
  CopyNotFetched(:final problem) => problem.text,
  BackupFailure(:final problem) => problem.whenRestoring.text,
  BucketRefused(:final refusal) => refusal.text,
  BucketUnreachable() => RestoreProblem.unreachable.text,
  _ => null,
};
