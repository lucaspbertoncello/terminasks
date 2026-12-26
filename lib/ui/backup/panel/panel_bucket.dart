import 'package:terminasks/domain/backup/backup_copy.dart';
import 'package:terminasks/ui/backup/bucket_status.dart';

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
