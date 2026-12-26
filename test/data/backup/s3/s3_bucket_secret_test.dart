import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/backup/s3/s3_bucket.dart';
import 'package:terminasks/domain/backup/backup_failure.dart';
import 'package:terminasks/domain/backup/bucket_failure.dart';

import '../../../support/backup/bucket_on.dart';
import '../../../support/backup/bucket_server.dart';
import '../../../support/backup/example_key.dart';
import '../../../support/backup/sample_copy.dart';
import '../../../support/http/answer.dart';
import '../../../support/http/cut_after.dart';
import '../../../support/http/real_network.dart';
import '../../../support/http/reply.dart';

/// Something that is only in the body of the answers.
const String _bodyMark = 'only-in-the-body';

/// An error as S3 writes it, which gives back what it was sent.
Reply _tellingError(int status, String code) {
  return Reply((request) {
    final sent = request.headers.value('authorization');
    return answer(
      status,
      body:
          '<Error><Code>$code</Code><Message>$_bodyMark</Message>'
          '<StringToSign>$sent ${exampleKey.secret}</StringToSign></Error>',
    ).act(request);
  });
}

/// A way of failing: what the server does, and what is asked of it.
typedef _Failing = ({Reply reply, Future<void> Function(S3Bucket) ask});

Future<void> _list(S3Bucket bucket) => bucket.list(exampleKey);

Future<void> _send(S3Bucket bucket) {
  return bucket.send(exampleKey, sampleCopy, sampleFile());
}

Future<void> _sendNothing(S3Bucket bucket) {
  return bucket.send(exampleKey, sampleCopy, newTarget());
}

Future<void> _fetch(S3Bucket bucket) {
  return bucket.fetch(exampleKey, sampleCopy, newTarget());
}

final Map<String, _Failing> _failures = {
  'the secret is wrong': (
    reply: _tellingError(403, 'SignatureDoesNotMatch'),
    ask: _list,
  ),
  'S3 refuses with a code of its own': (
    reply: _tellingError(400, 'InvalidRequest'),
    ask: _send,
  ),
  'the copy is not whole': (
    reply: answer(
      200,
      body: _bodyMark,
      headers: {'x-amz-checksum-sha256': 'of-another'},
    ),
    ask: _fetch,
  ),
  'the answer is not of S3': (reply: answer(200, body: _bodyMark), ask: _list),
  'the connection is cut': (reply: cutAfter(_bodyMark), ask: _send),
  'the file is not there': (reply: answer(200), ask: _sendNothing),
};

void main() {
  useRealNetwork();

  for (final MapEntry(key: moment, value: failing) in _failures.entries) {
    test('nothing of the request is told when $moment', () async {
      final server = await BucketServer.start();
      server.replies = [failing.reply];

      final error = await failing
          .ask(bucketOn(server))
          .then<Object?>((_) => null, onError: (Object error) => error);

      expect(error, anyOf(isA<BucketFailure>(), isA<BackupFailure>()));
      for (final hidden in [
        exampleKey.secret,
        exampleKey.id,
        'AWS4-HMAC-SHA256',
        'authorization',
        _bodyMark,
      ]) {
        expect('$error'.contains(hidden), isFalse);
      }
    });
  }
}
