import 'package:terminasks/domain/backup/backup_copy.dart';
import 'package:terminasks/domain/backup/listed_backup.dart';
import 'package:terminasks/ui/backup/backups_state.dart';
import 'package:terminasks/ui/backup/bucket_status.dart';

/// The lines of the list in [state]. The copy that is coming, and the one that
/// was not restored, stay until that is over: the key of their bucket may leave
/// meanwhile.
List<ListedBackup> linesOf(BackupsState state) {
  return listedBackups(
    onDisk: state.onDisk,
    inBucket: copiesInBucket(state.bucket),
    asked: [?state.fetching, ?state.copyProblem?.copy],
  );
}

/// The copies that [status] says are in the bucket: none without a key, and
/// null while it is not known.
List<BackupCopy>? copiesInBucket(BucketStatus status) {
  return switch (status) {
    BucketListed(:final copies) => copies,
    BucketWithoutKey() => const [],
    BucketLooking() || BucketSilent() || BucketClosed() => null,
  };
}

/// The name of the bucket of the key, or null when there is no key or the vault
/// did not answer yet.
String? bucketOfKey(BucketStatus status) {
  return switch (status) {
    BucketWithoutKey() => null,
    BucketLooking(:final bucket) => bucket,
    BucketSilent(:final bucket) => bucket,
    BucketListed(:final bucket) => bucket,
    BucketClosed(:final bucket) => bucket,
  };
}
