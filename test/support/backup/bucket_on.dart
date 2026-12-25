import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/backup/s3/s3_bucket.dart';
import 'package:terminasks/data/backup/s3/s3_patience.dart';

import 'bucket_server.dart';

/// When every request of the tests is signed.
final DateTime signedAt = DateTime.utc(2026, 12, 24, 11, 12, 34);

/// The copies that are in [server]. It is closed when the test ends.
S3Bucket bucketOn(
  BucketServer server, {
  String folder = 'terminasks/',
  S3Patience patience = const S3Patience(),
  Uri Function({required String bucket, required String region})? addressOf,
}) {
  final bucket = S3Bucket(
    folder: folder,
    now: () => signedAt,
    addressOf: addressOf ?? server.addressOf,
    patience: patience,
  );
  addTearDown(bucket.close);
  return bucket;
}
