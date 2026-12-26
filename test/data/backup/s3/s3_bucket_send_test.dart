import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/backup/backup_failure.dart';
import 'package:terminasks/domain/backup/backup_refusal.dart';

import '../../../support/backup/bucket_on.dart';
import '../../../support/backup/bucket_replies.dart';
import '../../../support/backup/bucket_server.dart';
import '../../../support/backup/example_key.dart';
import '../../../support/backup/is_backup_failure.dart';
import '../../../support/backup/is_bucket_failure.dart';
import '../../../support/backup/sample_copy.dart';
import '../../../support/http/answer.dart';
import '../../../support/http/hotel_page.dart';
import '../../../support/http/real_network.dart';

void main() {
  useRealNetwork();

  late BucketServer server;
  setUp(() async {
    server = await BucketServer.start();
    server.replies = [answer(200)];
  });

  test('the file goes whole, with its size and its sum', () async {
    final file = sampleFile(length: 1 << 20);
    final bytes = file.readAsBytesSync();

    await bucketOn(server).send(exampleKey, sampleCopy, file);

    expect(server.methods, ['HEAD', 'PUT']);
    final request = server.received.last;
    expect(request.address, '/$sampleKey');
    expect(request.headers['content-length'], '${bytes.length}');
    expect(request.headers, isNot(contains('transfer-encoding')));
    expect(
      request.headers['x-amz-checksum-sha256'],
      base64.encode(sha256.convert(bytes).bytes),
    );
    expect(request.headers['x-amz-content-sha256'], '${sha256.convert(bytes)}');
    expect(request.body, bytes);
  });

  test('it goes to the folder of this app, and to no other', () async {
    await bucketOn(
      server,
      folder: 'terminasks/teste/',
    ).send(exampleKey, sampleCopy, sampleFile());

    expect(
      server.received.last.address,
      '/terminasks/teste/2026-12-24-081200.sqlite',
    );
  });

  test('the size and the sum are signed', () async {
    await bucketOn(server).send(exampleKey, sampleCopy, sampleFile());

    final request = server.received.last;
    expect(
      request.authorization,
      contains(
        'SignedHeaders=content-length;host;x-amz-checksum-sha256;'
        'x-amz-content-sha256;x-amz-date,',
      ),
    );
    expect(
      request.authorization,
      request.authorizationOf(exampleKey, region: 'sa-east-1', now: signedAt),
    );
  });

  test('a refusal after the whole file says why', () async {
    server.replies = [s3Error(403, 'AccessDenied')];

    await expectLater(
      bucketOn(server)
          .send(exampleKey, sampleCopy, sampleFile(length: 1 << 20)),
      throwsA(isRefused(RefusalCause.noPermission)),
    );
    expect(server.methods, ['HEAD', 'PUT']);
  });

  // S3 says nothing when it takes a copy.
  test('the page of a hotel did not take the copy', () async {
    server.replies = [hotelPage(200)];

    await expectLater(
      bucketOn(server).send(exampleKey, sampleCopy, sampleFile()),
      throwsA(isUnreachable),
    );
  });

  test('a file that is not there is a problem of the folder', () async {
    await expectLater(
      bucketOn(server).send(exampleKey, sampleCopy, newTarget()),
      throwsA(isBackupFailure(BackupProblem.folder)),
    );
    expect(server.methods, isEmpty);
  });

  test('so is one that goes away before it is sent', () async {
    final file = sampleFile();
    final bucket = bucketOn(
      server,
      addressOf: ({required bucket, required region}) {
        if (file.existsSync()) {
          file.deleteSync();
        }
        return server.addressOf(bucket: bucket, region: region);
      },
    );

    await expectLater(
      bucket.send(exampleKey, sampleCopy, file),
      throwsA(isBackupFailure(BackupProblem.folder)),
    );
    expect(server.regions, ['us-east-1', 'sa-east-1']);
  });
}
