import 'dart:io';

import 'package:terminasks/data/backup/s3/s3_connection.dart';
import 'package:terminasks/data/backup/s3/s3_request.dart';
import 'package:terminasks/domain/backup/backup_refusal.dart';
import 'package:terminasks/domain/backup/bucket_failure.dart';

/// The region that knows where every bucket is.
const String _anyRegion = 'us-east-1';

final RegExp _format = RegExp(r'^[a-z0-9-]+$');

/// Where each bucket is, as S3 said since the app opened.
final class S3Regions {
  /// Creates the regions, with none known yet.
  S3Regions(this._connection, {required this._addressOf});

  final S3Connection _connection;
  final Uri Function({required String bucket, required String region})
  _addressOf;
  final Map<String, String> _known = {};

  /// The region of [bucket]. Only the first time it asks S3, which has [limit]
  /// to answer.
  ///
  /// Throws a [BucketFailure] when the bucket does not exist or nobody answers.
  Future<String> of(String bucket, {required Duration Function() limit}) async {
    return _known[bucket] ??= await _ask(bucket, limit);
  }

  /// Makes the next [of] ask for the region of [bucket] again.
  void forget(String bucket) => _known.remove(bucket);

  /// S3 says it to anyone, also when it refuses the rest.
  Future<String> _ask(String bucket, Duration Function() limit) async {
    final answer = await _connection.ask(
      S3Request('HEAD', limit: limit),
      address: _addressOf(bucket: bucket, region: _anyRegion),
    );
    if (answer.status == HttpStatus.notFound) {
      throw const BucketRefused(BackupRefusal(RefusalCause.noBucket));
    }
    final region = answer.region;
    // It becomes part of the address that the signed requests go to.
    if (region == null || !_format.hasMatch(region)) {
      throw const BucketUnreachable();
    }
    return region;
  }
}
