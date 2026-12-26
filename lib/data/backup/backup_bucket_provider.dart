import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/data/backup/backup_bucket.dart';
import 'package:terminasks/data/backup/s3/s3_address.dart';
import 'package:terminasks/data/backup/s3/s3_bucket.dart';
import 'package:terminasks/data/clock/read_now_provider.dart';
import 'package:terminasks/data/version/app_build_provider.dart';

/// The copies in S3, in the folder of this build. What is under way ends when
/// the app lets go of it.
final Provider<BackupBucket> backupBucketProvider = Provider((ref) {
  final bucket = S3Bucket(
    folder: ref.watch(appBuildProvider).bucketFolder,
    now: ref.watch(readNowProvider),
    addressOf: s3Address,
  );
  ref.onDispose(bucket.close);
  return bucket;
});
