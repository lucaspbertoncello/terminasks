import 'dart:io';

import 'package:terminasks/data/backup/s3/s3_signer.dart';
import 'package:terminasks/domain/backup/bucket_key.dart';

/// A request that arrived at the bucket of a test, as it was on the wire.
final class BucketRequest {
  /// Writes down the first part of [request]. The [body] is still to come.
  BucketRequest(HttpRequest request)
    : method = request.method,
      address = '${request.uri}' {
    request.headers.forEach((name, values) => headers[name] = values.join(','));
  }

  /// What it asks for: `HEAD`, `GET` or `PUT`.
  final String method;

  /// The path and the parameters.
  final String address;

  /// Every header, by its name in small letters.
  final Map<String, String> headers = {};

  /// What came after the headers, as far as the server read it.
  final List<int> body = [];

  /// The signature that it came with, or null.
  String? get authorization => headers[HttpHeaders.authorizationHeader];

  /// The signature that S3 works out from what arrived, to compare with
  /// [authorization].
  String? authorizationOf(
    BucketKey key, {
    required String region,
    required DateTime now,
  }) {
    final names = RegExp('SignedHeaders=([^,]*),')
        .firstMatch('$authorization')?[1];
    // The signer puts these three by itself.
    final given = {...?names?.split(';')}
      ..removeAll(const ['host', 'x-amz-date', 'x-amz-content-sha256']);
    return signedHeaders(
      method: method,
      uri: Uri.parse('http://${headers[HttpHeaders.hostHeader]}$address'),
      headers: {for (final name in given) name: '${headers[name]}'},
      bodySha256: '${headers['x-amz-content-sha256']}',
      key: key,
      region: region,
      now: now,
    )[HttpHeaders.authorizationHeader];
  }
}
