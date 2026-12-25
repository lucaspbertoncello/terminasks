import 'dart:io';

import 'package:terminasks/domain/backup/backup_copy.dart';
import 'package:terminasks/domain/backup/bucket_key.dart';

/// The folder of the copies in S3. Every call may throw a `BucketFailure`.
///
/// The key comes already checked: the texts of every [BucketKey] given here
/// have no `BucketKey.problemOf`, since the bucket becomes part of an address.
abstract interface class BackupBucket {
  /// The copies that are in the bucket of [key], the newest first.
  Future<List<BackupCopy>> list(BucketKey key);

  /// Puts [copy], which is in [file], in the bucket of [key].
  ///
  /// A file that does not let itself be read is a `BackupFailure`.
  Future<void> send(BucketKey key, BackupCopy copy, File file);

  /// Writes in [target] the [copy] that is in the bucket of [key].
  ///
  /// What the disk refuses goes on as it came. After any failure, what is in
  /// [target] is not the copy.
  Future<void> fetch(BucketKey key, BackupCopy copy, File target);

  /// Ends what is under way, and refuses what comes after.
  void close();
}
