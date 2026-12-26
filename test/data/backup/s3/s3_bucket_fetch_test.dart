import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/backup/backup_refusal.dart';
import 'package:terminasks/domain/backup/restore_failure.dart';

import '../../../support/backup/bucket_on.dart';
import '../../../support/backup/bucket_replies.dart';
import '../../../support/backup/bucket_server.dart';
import '../../../support/backup/example_key.dart';
import '../../../support/backup/is_bucket_failure.dart';
import '../../../support/backup/sample_copy.dart';
import '../../../support/http/answer_bytes.dart';
import '../../../support/http/hotel_page.dart';
import '../../../support/http/real_network.dart';
import '../../../support/http/reply.dart';

/// Answers with a copy that has these [bytes]. S3 says the sum of [summed].
Reply _copyWith(List<int> bytes, {List<int>? summed}) {
  return answerBytes(
    200,
    bytes,
    headers: {
      if (summed != null)
        'x-amz-checksum-sha256': base64.encode(sha256.convert(summed).bytes),
    },
  );
}

void main() {
  useRealNetwork();

  // With bytes that are no text at all.
  final bytes = [for (var i = 0; i < 300000; i++) i % 251];

  late BucketServer server;
  late File target;
  setUp(() async {
    server = await BucketServer.start();
    target = newTarget();
  });

  /// Brings the sample copy to [target].
  Future<void> fetch() {
    return bucketOn(server).fetch(exampleKey, sampleCopy, target);
  }

  test('it asks for the copy and its sum, signed as it is sent', () async {
    server.replies = [_copyWith(bytes, summed: bytes)];

    await fetch();

    expect(server.methods, ['HEAD', 'GET']);
    final request = server.received.last;
    expect(request.address, '/$sampleKey');
    expect(request.headers['x-amz-checksum-mode'], 'ENABLED');
    expect(request.authorization, contains(';x-amz-checksum-mode;'));
    expect(
      request.authorization,
      request.authorizationOf(exampleKey, region: 'sa-east-1', now: signedAt),
    );
  });

  test('it comes from the folder of this app, and from no other', () async {
    server.replies = [_copyWith(bytes)];

    await bucketOn(
      server,
      folder: 'terminasks/teste/',
    ).fetch(exampleKey, sampleCopy, target);

    expect(
      server.received.last.address,
      '/terminasks/teste/2026-12-24-081200.sqlite',
    );
  });

  test('the copy takes the place of what was in the file', () async {
    server.replies = [_copyWith(bytes, summed: bytes)];
    target.writeAsBytesSync([...bytes, ...bytes]);

    await fetch();

    expect(target.readAsBytesSync(), bytes);
  });

  test('a copy with another sum did not come whole', () async {
    server.replies = [_copyWith(bytes, summed: bytes.sublist(1))];

    await expectLater(
      fetch(),
      throwsA(isNotFetched(RestoreProblem.incomplete)),
    );
  });

  test('a copy with no sum is worth as it came', () async {
    server.replies = [_copyWith(bytes)];

    await fetch();

    expect(target.readAsBytesSync(), bytes);
  });

  test('what the disk refuses goes on as it came', () async {
    server.replies = [_copyWith(bytes)];
    target = File('${target.parent.path}/missing/fetched.sqlite');

    await expectLater(fetch(), throwsA(isA<FileSystemException>()));
  });

  for (final (status, code) in [(404, 'NoSuchKey'), (403, 'AccessDenied')]) {
    group('after $code', () {
      test('a copy that is not in the list is gone', () async {
        server.replies = [
          s3Error(status, code),
          listOf(['terminasks/2026-12-23-081200.sqlite']),
        ];

        await expectLater(fetch(), throwsA(isNotFetched(RestoreProblem.gone)));
        expect(server.methods, ['HEAD', 'GET', 'GET']);
        expect(server.received.last.address, contains('list-type=2'));
      });

      test('a copy that is in the list needs a permission', () async {
        server.replies = [
          s3Error(status, code),
          listOf([sampleKey]),
        ];

        await expectLater(
          fetch(),
          throwsA(isRefused(RefusalCause.noPermission)),
        );
        expect(server.methods, ['HEAD', 'GET', 'GET']);
      });

      test('so does a list that is refused', () async {
        server.replies = [
          s3Error(status, code),
          s3Error(403, 'InvalidAccessKeyId'),
        ];

        await expectLater(
          fetch(),
          throwsA(isRefused(RefusalCause.noPermission)),
        );
      });

      test('a list with no answer says nothing of the copy', () async {
        server.replies = [s3Error(status, code), hotelPage(200)];

        await expectLater(fetch(), throwsA(isUnreachable));
      });
    });
  }

  test('any other refusal does not need the list', () async {
    server.replies = [s3Error(403, 'RequestTimeTooSkewed')];

    await expectLater(fetch(), throwsA(isRefused(RefusalCause.wrongClock)));
    expect(server.methods, ['HEAD', 'GET']);
  });

  test('a copy that was refused writes nothing', () async {
    server.replies = [s3Error(403, 'InvalidAccessKeyId')];

    await expectLater(fetch(), throwsA(isRefused(RefusalCause.unknownKey)));
    expect(target.existsSync(), isFalse);
  });
}
