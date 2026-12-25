import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/backup/s3/s3_answer.dart';
import 'package:terminasks/domain/backup/backup_refusal.dart';

import '../../../support/backup/bucket_replies.dart';
import '../../../support/backup/is_bucket_failure.dart';

S3Answer _error(int status, String code) {
  return S3Answer(status: status, text: s3ErrorText(code));
}

/// What a page of the list with this [text] has.
S3Page _page(String text) => S3Answer(status: 200, text: text).page;

void main() {
  test('only 200 is what was asked', () {
    expect(const S3Answer(status: 200).isOk, isTrue);
    expect(const S3Answer(status: 204).isOk, isFalse);
    expect(const S3Answer(status: 301).isOk, isFalse);
  });

  group('an error of S3', () {
    for (final (status, code, cause) in const [
      (404, 'NoSuchBucket', RefusalCause.noBucket),
      (403, 'InvalidAccessKeyId', RefusalCause.unknownKey),
      (403, 'SignatureDoesNotMatch', RefusalCause.wrongSecret),
      (403, 'AccessDenied', RefusalCause.noPermission),
      (403, 'RequestTimeTooSkewed', RefusalCause.wrongClock),
    ]) {
      test('$code is ${cause.name}', () {
        expect(_error(status, code).failure, isRefused(cause));
      });
    }

    test('any other code is told as it is', () {
      expect(
        _error(400, 'InvalidRequest').failure,
        isRefused(RefusalCause.other, code: 'InvalidRequest'),
      );
    });

    for (final (status, code) in const [
      (500, 'InternalError'),
      (503, 'SlowDown'),
      (307, 'TemporaryRedirect'),
      (400, 'RequestTimeout'),
      (400, 'IncompleteBody'),
      (409, 'OperationAborted'),
    ]) {
      test('$status $code is no answer', () {
        expect(_error(status, code).failure, isUnreachable);
      });
    }

    for (final (what, text) in const [
      ('nothing', ''),
      ('a page', '<html><body><code>AccessDenied</code></body></html>'),
      ('a code alone', '<Code>AccessDenied</Code>'),
      ('an error with no code', '<Error><Message>no</Message></Error>'),
    ]) {
      test('403 with $what is not of S3', () {
        final answer = S3Answer(status: 403, text: text);

        expect(answer.errorCode, isNull);
        expect(answer.failure, isUnreachable);
      });
    }
  });

  test('two answers tell of another region', () {
    expect(_error(301, 'PermanentRedirect').isOfAnotherRegion, isTrue);
    expect(
      _error(400, 'AuthorizationHeaderMalformed').isOfAnotherRegion,
      isTrue,
    );
    expect(_error(403, 'AccessDenied').isOfAnotherRegion, isFalse);
    expect(const S3Answer(status: 301).isOfAnotherRegion, isFalse);
  });

  group('a page of the list', () {
    test('has the keys, in the order they came', () {
      final page = _page(listText(['terminasks/b', 'terminasks/a']));

      expect(page.keys, ['terminasks/b', 'terminasks/a']);
      expect(page.nextToken, isNull);
    });

    test('may have none', () {
      expect(_page(listText([])).keys, isEmpty);
    });

    test('says how to ask for the next one', () {
      expect(_page(listText([], nextToken: 'a+b/c=')).nextToken, 'a+b/c=');
    });

    test('is the last one when it says so', () {
      final text = listText([], nextToken: 'a').replaceAll('>true<', '>false<');

      expect(_page(text).nextToken, isNull);
    });

    test('has the signs of XML undone, and only once', () {
      final page = _page(
        listText([
          'a&amp;b&lt;c&gt;d&quot;e&apos;f',
          '&amp;lt;',
        ], nextToken: 'x&amp;y'),
      );

      expect(page.keys, ['a&b<c>d"e\'f', '&lt;']);
      expect(page.nextToken, 'x&y');
    });

    for (final (what, text) in [
      ('a page of the web', '<html><body>Welcome</body></html>'),
      ('nothing', ''),
      (
        'half a list',
        listText(['terminasks/a']).replaceAll('</ListBucketResult>', ''),
      ),
      (
        'a list that goes on without saying how',
        listText([]).replaceAll('>false<', '>true<'),
      ),
    ]) {
      test('is not $what', () {
        expect(() => _page(text), throwsA(isUnreachable));
      });
    }
  });
}
