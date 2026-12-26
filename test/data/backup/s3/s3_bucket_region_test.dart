import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/backup/backup_refusal.dart';
import 'package:terminasks/domain/backup/bucket_key.dart';

import '../../../support/backup/bucket_on.dart';
import '../../../support/backup/bucket_replies.dart';
import '../../../support/backup/bucket_server.dart';
import '../../../support/backup/example_key.dart';
import '../../../support/backup/is_bucket_failure.dart';
import '../../../support/backup/sample_copy.dart';
import '../../../support/http/answer.dart';
import '../../../support/http/hotel_page.dart';
import '../../../support/http/real_network.dart';

void main() {
  useRealNetwork();

  late BucketServer server;
  setUp(() async => server = await BucketServer.start());

  test('it is asked in us-east-1, with no signature', () async {
    await bucketOn(server).list(exampleKey);

    final question = server.received.first;
    expect(question.method, 'HEAD');
    expect(question.address, '/');
    expect(question.headers.keys, isNot(contains(startsWith('x-amz-'))));
    expect(question.authorization, isNull);
    expect(server.regions, ['us-east-1', 'sa-east-1']);
  });

  for (final status in [200, 301, 400, 403]) {
    test('it is in an answer $status', () async {
      server.regionReplies = [regionIs('eu-west-3', status: status)];

      await bucketOn(server).list(exampleKey);

      expect(server.methods, ['HEAD', 'GET']);
      expect(server.regions.last, 'eu-west-3');
      expect(
        server.received.last.authorization,
        contains('/eu-west-3/s3/aws4_request'),
      );
    });
  }

  test('404 is a bucket that does not exist, and is asked again', () async {
    final bucket = bucketOn(server);
    server.regionReplies = [answer(404), regionIs('sa-east-1')];

    await expectLater(
      bucket.list(exampleKey),
      throwsA(isRefused(RefusalCause.noBucket)),
    );
    expect(server.methods, ['HEAD']);

    await bucket.list(exampleKey);
    expect(server.methods, ['HEAD', 'HEAD', 'GET']);
  });

  for (final (what, reply) in [
    ('without the region', answer(200)),
    ('of a hotel', hotelPage(302)),
    ('with what is not a region', regionIs('sa-east-1.example.com/')),
  ]) {
    test('an answer $what is not of S3', () async {
      server.regionReplies = [reply];

      await expectLater(
        bucketOn(server).list(exampleKey),
        throwsA(isUnreachable),
      );
      expect(server.methods, ['HEAD']);
    });
  }

  test('it is asked once for each bucket', () async {
    final bucket = bucketOn(server);
    final otherKey = BucketKey(
      bucket: 'otherbucket',
      id: exampleKey.id,
      secret: exampleKey.secret,
    );

    await bucket.list(exampleKey);
    await bucket.list(exampleKey);
    await bucket.list(otherKey);
    await bucket.list(exampleKey);

    expect(server.methods, ['HEAD', 'GET', 'GET', 'HEAD', 'GET', 'GET']);
  });

  for (final (status, code) in [
    (301, 'PermanentRedirect'),
    (400, 'AuthorizationHeaderMalformed'),
  ]) {
    test('after $code everything is done again, in the new one', () async {
      final bucket = bucketOn(server);
      server
        ..regionReplies = [regionIs('sa-east-1'), regionIs('eu-west-3')]
        ..replies = [
          s3Error(status, code),
          listOf([sampleKey]),
        ];

      expect(await bucket.list(exampleKey), [sampleCopy]);
      expect(server.methods, ['HEAD', 'GET', 'HEAD', 'GET']);

      await bucket.list(exampleKey);
      expect(server.methods.skip(4), ['GET']);
      expect(server.regions.last, 'eu-west-3');
    });

    test('$code twice is a refusal', () async {
      server.replies = [s3Error(status, code)];

      await expectLater(
        bucketOn(server).list(exampleKey),
        throwsA(isRefused(RefusalCause.other, code: code)),
      );
      expect(server.methods, ['HEAD', 'GET', 'HEAD', 'GET']);
    });
  }

  test('the whole copy is sent again to the new one', () async {
    server
      ..regionReplies = [regionIs('sa-east-1'), regionIs('eu-west-3')]
      ..replies = [s3Error(301, 'PermanentRedirect'), answer(200)];
    final file = sampleFile();

    await bucketOn(server).send(exampleKey, sampleCopy, file);

    expect(server.methods, ['HEAD', 'PUT', 'HEAD', 'PUT']);
    expect(server.received.last.body, file.readAsBytesSync());
  });

  test('nobody is followed to another address', () async {
    server
      ..regionReplies = [
        answer(
          301,
          headers: {'location': '/away', 'x-amz-bucket-region': 'sa-east-1'},
        ),
      ]
      ..replies = [hotelPage(302)];

    await expectLater(
      bucketOn(server).list(exampleKey),
      throwsA(isUnreachable),
    );
    expect(server.methods, ['HEAD', 'GET']);
  });
}
