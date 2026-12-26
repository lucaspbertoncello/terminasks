import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/backup/s3/s3_bucket.dart';

import '../../../support/backup/bucket_on.dart';
import '../../../support/backup/bucket_replies.dart';
import '../../../support/backup/bucket_server.dart';
import '../../../support/backup/example_key.dart';
import '../../../support/backup/is_bucket_failure.dart';
import '../../../support/backup/sample_copy.dart';
import '../../../support/http/half_answers.dart';
import '../../../support/http/hold_after.dart';
import '../../../support/http/real_network.dart';
import '../../../support/http/reply.dart';

/// Less than any wait of the app.
const Duration _soon = Duration(seconds: 5);

/// Waits until the answers that were [written] had the time to be read: nothing
/// tells when the app has a part of a list.
Future<void> _readOf(List<Completer<void>> written) async {
  await Future.wait([for (final one in written) one.future]);
  await Future<void>.delayed(const Duration(milliseconds: 100));
}

/// Waits until a part of the copy is in [target].
Future<void> _bytesIn(File target) async {
  final waited = Stopwatch()..start();
  while (!target.existsSync() || target.lengthSync() == 0) {
    if (waited.elapsed > _soon) {
      fail('Nothing of the copy came.');
    }
    await Future<void>.delayed(const Duration(milliseconds: 5));
  }
}

void main() {
  useRealNetwork();

  late BucketServer server;
  setUp(() async => server = await BucketServer.start());

  /// Checks that each of [asked] ends soon when [bucket] closes, after
  /// [arrived].
  Future<void> expectEnded(
    S3Bucket bucket,
    List<Future<void>> asked, {
    required Future<void> arrived,
  }) async {
    final ended = Future.wait([
      for (final one in asked)
        expectLater(one.timeout(_soon), throwsA(isUnreachable)),
    ]);
    await arrived;
    bucket.close();
    await ended;
  }

  test('it ends a list before the answer', () async {
    final arrived = Completer<void>();
    server.replies = [holdAfter('', written: arrived)];
    final bucket = bucketOn(server);

    await expectEnded(bucket, [
      bucket.list(exampleKey),
    ], arrived: arrived.future);
  });

  for (final MapEntry(key: what, value: text) in halfAnswers.entries) {
    test('it ends a list in the middle of an answer $what', () async {
      final written = Completer<void>();
      server.replies = [holdAfter(text, written: written)];
      final bucket = bucketOn(server);

      await expectEnded(bucket, [
        bucket.list(exampleKey),
      ], arrived: _readOf([written]));
    });

    test('it ends a download in the middle of a copy $what', () async {
      server.replies = [holdAfter(text)];
      final bucket = bucketOn(server);
      final target = newTarget();

      await expectEnded(bucket, [
        bucket.fetch(exampleKey, sampleCopy, target),
      ], arrived: _bytesIn(target));
    });
  }

  test('it ends everything that is in the middle, not only one', () async {
    final written = [for (var i = 0; i < 3; i++) Completer<void>()];
    server.replies = [
      for (final one in written)
        holdAfter(halfAnswers['with its size']!, written: one),
    ];
    final bucket = bucketOn(server);

    await expectEnded(bucket, [
      bucket.list(exampleKey),
      bucket.send(exampleKey, sampleCopy, sampleFile()),
      bucket.fetch(exampleKey, sampleCopy, newTarget()),
    ], arrived: _readOf(written));
  });

  test('it ends a send in the middle of the file', () async {
    final arrived = Completer<void>();
    server.replies = [
      Reply((request) {
        arrived.complete();
        return stopReading.act(request);
      }, readsBody: false),
    ];
    final bucket = bucketOn(server);

    await expectEnded(bucket, [
      bucket.send(exampleKey, sampleCopy, sampleFile(length: 4 << 20)),
    ], arrived: arrived.future);
  });

  test('it ends a connection that is not safe yet', () async {
    final arrived = Completer<void>();
    final door = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
    addTearDown(door.close);
    door.listen((socket) {
      addTearDown(socket.destroy);
      arrived.complete();
    });
    final bucket = bucketOn(
      server,
      addressOf: ({required bucket, required region}) =>
          Uri.parse('https://${door.address.host}:${door.port}'),
    );

    await expectEnded(bucket, [
      bucket.list(exampleKey),
    ], arrived: arrived.future);
  });

  test('between the region and the list, the list is not asked', () async {
    late final S3Bucket copies;
    copies = bucketOn(
      server,
      addressOf: ({required bucket, required region}) {
        if (region == 'sa-east-1') {
          copies.close();
        }
        return server.addressOf(bucket: bucket, region: region);
      },
    );

    await expectLater(copies.list(exampleKey), throwsA(isUnreachable));
    expect(server.methods, ['HEAD']);
  });

  test('nothing else is asked after it', () async {
    final bucket = bucketOn(server)
      ..close()
      ..close();

    await expectLater(bucket.list(exampleKey), throwsA(isUnreachable));
    await expectLater(
      bucket.send(exampleKey, sampleCopy, sampleFile()),
      throwsA(isUnreachable),
    );
    await expectLater(
      bucket.fetch(exampleKey, sampleCopy, newTarget()),
      throwsA(isUnreachable),
    );
    expect(server.received, isEmpty);
  });
}
