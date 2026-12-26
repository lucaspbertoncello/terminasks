import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/backup/s3/s3_patience.dart';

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
import '../../../support/http/slow_answer.dart';

const Duration _short = Duration(milliseconds: 300);

/// Less than any wait of the app that a test leaves as it is.
const Duration _soon = Duration(seconds: 5);

void main() {
  useRealNetwork();

  late BucketServer server;
  setUp(() async => server = await BucketServer.start());

  /// Checks that [asked] is given up for lack of an answer, soon but not
  /// before [_short].
  Future<void> expectGivenUp(Future<void> Function() asked) async {
    final waited = Stopwatch()..start();
    await expectLater(asked(), throwsA(isUnreachable));
    // A timer of Windows may ring up to 16 ms before.
    expect(waited.elapsed, greaterThan(_short * 0.9));
    expect(waited.elapsed, lessThan(_soon));
  }

  group('a list has a time for all of it', () {
    const patience = S3Patience(list: _short);

    test('when nobody answers', () async {
      final abandoned = Completer<void>();
      server.replies = [holdAfter('', abandoned: abandoned)];

      await expectGivenUp(
        () => bucketOn(server, patience: patience).list(exampleKey),
      );
      await abandoned.future.timeout(_soon);
    });

    test('when nobody says the region', () async {
      server.regionReplies = [holdAfter('')];

      await expectGivenUp(
        () => bucketOn(server, patience: patience).list(exampleKey),
      );
    });

    test('and the region has a part of it', () async {
      server
        ..regionReplies = [
          Reply((request) async {
            await Future<void>.delayed(const Duration(milliseconds: 500));
            await regionIs('sa-east-1').act(request);
          }),
        ]
        ..replies = [holdAfter('')];
      final waited = Stopwatch()..start();

      await expectLater(
        bucketOn(
          server,
          patience: const S3Patience(list: Duration(seconds: 1)),
        ).list(exampleKey),
        throwsA(isUnreachable),
      );

      expect(server.methods, ['HEAD', 'GET']);
      expect(waited.elapsed, lessThan(const Duration(milliseconds: 1300)));
    });

    test('when it comes little by little', () async {
      server.replies = [
        slowAnswer(
          List.filled(50, 'a'),
          pause: const Duration(milliseconds: 50),
        ),
      ];

      await expectGivenUp(
        () => bucketOn(server, patience: patience).list(exampleKey),
      );
    });

    test('when its pages have no end', () async {
      server.replies = [listOf([], nextToken: 'more')];

      await expectGivenUp(
        () => bucketOn(server, patience: patience).list(exampleKey),
      );
    });
  });

  group('a download has a time of silence', () {
    const patience = S3Patience(silence: _short);

    test('before the headers', () async {
      server.replies = [holdAfter('')];

      await expectGivenUp(
        () => bucketOn(
          server,
          patience: patience,
        ).fetch(exampleKey, sampleCopy, newTarget()),
      );
    });

    for (final MapEntry(key: what, value: text) in halfAnswers.entries) {
      test('in the middle of a copy $what', () async {
        final abandoned = Completer<void>();
        server.replies = [holdAfter(text, abandoned: abandoned)];

        await expectGivenUp(
          () => bucketOn(
            server,
            patience: patience,
          ).fetch(exampleKey, sampleCopy, newTarget()),
        );
        await abandoned.future.timeout(_soon);
      });
    }

    test('and one that is slow but never silent gets to the end', () async {
      server.replies = [
        slowAnswer(
          List.filled(10, 'piece '),
          pause: const Duration(milliseconds: 60),
        ),
      ];
      final target = newTarget();

      await bucketOn(
        server,
        patience: patience,
      ).fetch(exampleKey, sampleCopy, target);

      expect(target.readAsStringSync(), 'piece ' * 10);
    });
  });

  group('a send has a time for all of it', () {
    const patience = S3Patience(sending: _short);

    for (final (what, reply, length) in [
      ('S3 stops reading', stopReading, 4 << 20),
      ('nobody answers', holdAfter(''), 1000),
      ('the answer has no end', holdAfter('HTTP/1.1 200 OK\r\n\r\n'), 1000),
    ]) {
      test('when $what', () async {
        server.replies = [reply];

        await expectGivenUp(
          () => bucketOn(
            server,
            patience: patience,
          ).send(exampleKey, sampleCopy, sampleFile(length: length)),
        );
      });
    }
  });

  test('the region has the time of a list, whatever is asked', () async {
    server.regionReplies = [holdAfter('')];
    final bucket = bucketOn(server, patience: const S3Patience(list: _short));

    await expectGivenUp(
      () => bucket.send(exampleKey, sampleCopy, sampleFile()),
    );
    await expectGivenUp(
      () => bucket.fetch(exampleKey, sampleCopy, newTarget()),
    );
  });

  test('a connection that is never made safe is given up', () async {
    final door = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
    addTearDown(door.close);
    door.listen((socket) => addTearDown(socket.destroy));

    await expectGivenUp(
      () => bucketOn(
        server,
        patience: const S3Patience(connection: _short),
        addressOf: ({required bucket, required region}) =>
            Uri.parse('https://${door.address.host}:${door.port}'),
      ).list(exampleKey),
    );
  });
}
