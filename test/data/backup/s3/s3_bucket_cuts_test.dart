import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/backup/s3/s3_bucket.dart';

import '../../../support/backup/bucket_on.dart';
import '../../../support/backup/bucket_replies.dart';
import '../../../support/backup/bucket_server.dart';
import '../../../support/backup/example_key.dart';
import '../../../support/backup/is_bucket_failure.dart';
import '../../../support/backup/sample_copy.dart';
import '../../../support/http/answer_bytes.dart';
import '../../../support/http/cut_after.dart';
import '../../../support/http/hotel_page.dart';
import '../../../support/http/real_network.dart';
import '../../../support/http/reply.dart';

/// What can be asked of a bucket. The file to send is big enough not to be
/// gone before the cut.
final Map<String, Future<void> Function(S3Bucket bucket)> _requests = {
  'a list': (bucket) => bucket.list(exampleKey),
  'a send': (bucket) =>
      bucket.send(exampleKey, sampleCopy, sampleFile(length: 1 << 20)),
  'a download': (bucket) => bucket.fetch(exampleKey, sampleCopy, newTarget()),
};

/// What comes in the place of an answer of S3.
final Map<String, Reply> _breaks = {
  'a cut before the headers': cutAfter(''),
  'a cut in the headers': cutAfter('HTTP/1.1 200 OK\r\ncontent-le'),
  'a header that is not one': cutAfter('HTTP/1.1 200 OK\r\nx a: b\r\n\r\n'),
  'what is not HTTP': cutAfter('220 mail.example.com ready\r\n'),
  'a cut in the body': cutAfter(
    'HTTP/1.1 200 OK\r\ncontent-length: 1000\r\n\r\n<ListBucketResult>',
  ),
  'a page of 302': hotelPage(302),
  'a page of 403': hotelPage(403),
  'a page of 511': hotelPage(511),
  'an error of 500': s3Error(500, 'InternalError'),
  'an error of 503': s3Error(503, 'SlowDown'),
  'a detour of 307': s3Error(307, 'TemporaryRedirect'),
};

void main() {
  useRealNetwork();

  late BucketServer server;
  setUp(() async => server = await BucketServer.start());

  for (final MapEntry(key: what, value: ask) in _requests.entries) {
    group('$what is not answered by', () {
      for (final MapEntry(key: name, value: reply) in _breaks.entries) {
        test(name, () async {
          server.replies = [reply];

          await expectLater(ask(bucketOn(server)), throwsA(isUnreachable));
          expect(server.received, hasLength(2));
        });
      }

      test('a door that is closed', () async {
        await server.stop();

        await expectLater(ask(bucketOn(server)), throwsA(isUnreachable));
      });
    });
  }

  test('a send that is cut in the body has no answer', () async {
    server.replies = [cutInBody];

    await expectLater(
      _requests['a send']!(bucketOn(server)),
      throwsA(isUnreachable),
    );
  });

  test('a send that S3 got tired of waiting for has no answer', () async {
    server.replies = [s3Error(400, 'RequestTimeout')];

    await expectLater(
      _requests['a send']!(bucketOn(server)),
      throwsA(isUnreachable),
    );
  });

  test('a list that ends in the middle, with no size, is no list', () async {
    server.replies = [
      cutAfter('HTTP/1.1 200 OK\r\n\r\n<ListBucketResult><Key>terminasks/'),
    ];

    await expectLater(
      bucketOn(server).list(exampleKey),
      throwsA(isUnreachable),
    );
  });

  test('neither is one with broken letters or compressed', () async {
    for (final (bytes, headers) in [
      ([0xC3, 0x28, 0xFF, 0xFE], const <String, String>{}),
      (
        gzip.encode(listText([sampleKey]).codeUnits),
        const {'content-encoding': 'gzip'},
      ),
    ]) {
      server.replies = [answerBytes(200, bytes, headers: headers)];

      await expectLater(
        bucketOn(server).list(exampleKey),
        throwsA(isUnreachable),
      );
    }
  });

  test('a connection that is not safe has no answer', () async {
    final bucket = bucketOn(
      server,
      addressOf: ({required bucket, required region}) {
        return server
            .addressOf(bucket: bucket, region: region)
            .replace(scheme: 'https');
      },
    );

    await expectLater(bucket.list(exampleKey), throwsA(isUnreachable));
    expect(server.received, isEmpty);
  });
}
