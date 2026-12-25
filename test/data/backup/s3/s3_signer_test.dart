import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/backup/s3/s3_signer.dart';

import '../../../support/backup/example_key.dart';

const String _bucket = 'https://examplebucket.s3.amazonaws.com';

/// The SHA-256 of nothing, and the one of `Welcome to Amazon S3.`.
const String _emptySha256 =
    'e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855';
const String _welcomeSha256 =
    '44ce7dd67c959e0d3524ffac1771dfbba87d2b6b4b4e99e42034a8b803f8b072';

/// The headers of a request signed with the key and, unless told otherwise, in
/// the moment and the region of the examples of AWS.
Map<String, String> _signed(
  String address, {
  String method = 'GET',
  Map<String, String> headers = const {},
  String bodySha256 = _emptySha256,
  String region = 'us-east-1',
  DateTime? now,
}) {
  return signedHeaders(
    method: method,
    uri: Uri.parse(address),
    headers: headers,
    bodySha256: bodySha256,
    key: exampleKey,
    region: region,
    now: now ?? DateTime.utc(2013, 5, 24),
  );
}

/// The `authorization` that carries [signature], over the headers called
/// [names].
String _authorization(
  String signature, {
  String names = 'host;x-amz-content-sha256;x-amz-date',
  String scope = '20130524/us-east-1',
}) {
  return 'AWS4-HMAC-SHA256 '
      'Credential=AKIAIOSFODNN7EXAMPLE/$scope/s3/aws4_request,'
      'SignedHeaders=$names,Signature=$signature';
}

void main() {
  group('the examples of AWS', () {
    test('a part of a file', () {
      final headers = _signed(
        '$_bucket/test.txt',
        headers: {'range': 'bytes=0-9'},
      );

      expect(headers, {
        'range': 'bytes=0-9',
        'x-amz-date': '20130524T000000Z',
        'x-amz-content-sha256': _emptySha256,
        'authorization': _authorization(
          'f0e8bdb87c964420e857bd35b5d6ed310bd44f0170aba48dd91039c6036bdb41',
          names: 'host;range;x-amz-content-sha256;x-amz-date',
        ),
      });
    });

    test('a file that is sent, with a code in its name', () {
      final headers = _signed(
        '$_bucket/test%24file.text',
        method: 'PUT',
        headers: {
          'x-amz-storage-class': 'REDUCED_REDUNDANCY',
          'date': 'Fri, 24 May 2013 00:00:00 GMT',
        },
        bodySha256: _welcomeSha256,
      );

      expect(headers, {
        'x-amz-storage-class': 'REDUCED_REDUNDANCY',
        'date': 'Fri, 24 May 2013 00:00:00 GMT',
        'x-amz-date': '20130524T000000Z',
        'x-amz-content-sha256': _welcomeSha256,
        'authorization': _authorization(
          '98ad721746da40c64f1a55b78f14c238d841ea1380cd77a1b5971af0ece108bd',
          names:
              'date;host;x-amz-content-sha256;x-amz-date;x-amz-storage-class',
        ),
      });
    });

    test('a list', () {
      expect(
        _signed('$_bucket/?max-keys=2&prefix=J')['authorization'],
        _authorization(
          '34b48302e7b5fa45bde8084f4b7868a86f0a534bc59db6670ed5711ef69dc6f7',
        ),
      );
    });

    test('a list without the bar and out of order', () {
      expect(
        _signed('$_bucket?prefix=J&max-keys=2')['authorization'],
        _authorization(
          '34b48302e7b5fa45bde8084f4b7868a86f0a534bc59db6670ed5711ef69dc6f7',
        ),
      );
    });
  });

  // Worked out in Python with the example key.
  group('worked out outside the app', () {
    test('another region, a local time and signs in a parameter', () {
      final headers = _signed(
        'https://examplebucket.s3.sa-east-1.amazonaws.com/'
        '?continuation-token=a%2Bb%2Fc%3D&list-type=2&prefix=terminasks%2F',
        region: 'sa-east-1',
        now: DateTime.utc(2026, 12, 24, 11, 12, 34).toLocal(),
      );

      expect(headers['x-amz-date'], '20261224T111234Z');
      expect(
        headers['authorization'],
        _authorization(
          'ad86cd3881915ad66fd3a2a52a909e74dc80c45a236492424c7277036eba46a0',
          scope: '20261224/sa-east-1',
        ),
      );
    });

    test('a port that is not the one of the protocol', () {
      expect(
        _signed('http://127.0.0.1:8080/?list-type=2')['authorization'],
        _authorization(
          '4b49cfb92bbb0c55cd385fd3897a818c6d9ab4056aa04b42c072e283ddea148f',
        ),
      );
    });

    test('a parameter whose name is the start of another comes first', () {
      expect(
        _signed('$_bucket/?list-type=2&list=1')['authorization'],
        _authorization(
          '3b9bad94242266fa8d5e693630bd06047284ad73a58e40ff9d28e4d76c54fa0a',
        ),
      );
    });
  });

  test('a fraction of a second is left out', () {
    final headers = _signed(
      _bucket,
      now: DateTime.utc(2026, 12, 24, 11, 12, 34, 987, 654),
    );

    expect(headers['x-amz-date'], '20261224T111234Z');
  });
}
