import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/backup/backup_refusal.dart';

import '../../../support/backup/bucket_on.dart';
import '../../../support/backup/bucket_replies.dart';
import '../../../support/backup/bucket_server.dart';
import '../../../support/backup/copy_named.dart';
import '../../../support/backup/example_key.dart';
import '../../../support/backup/is_bucket_failure.dart';
import '../../../support/http/hotel_page.dart';
import '../../../support/http/real_network.dart';

const String _older = '2026-12-23-094000-antes-de-restaurar.sqlite';
const String _newer = '2026-12-24-081200.sqlite';

void main() {
  useRealNetwork();

  late BucketServer server;
  setUp(() async => server = await BucketServer.start());

  test('it asks for the folder, signed as it is sent', () async {
    await bucketOn(server).list(exampleKey);

    final request = server.received.last;
    expect(request.method, 'GET');
    expect(request.address, '/?list-type=2&prefix=terminasks%2F');
    expect(request.authorization, isNotNull);
    expect(
      request.authorization,
      request.authorizationOf(exampleKey, region: 'sa-east-1', now: signedAt),
    );
  });

  test('it does not ask for a compressed answer', () async {
    await bucketOn(server).list(exampleKey);

    expect(
      server.received.expand((request) => request.headers.keys),
      isNot(contains('accept-encoding')),
    );
  });

  test('it has only the copies of the folder, the newest first', () async {
    server.replies = [
      listOf([
        'terminasks/',
        'terminasks/$_older',
        'terminasks/$_newer',
        'terminasks/teste/2026-12-25-081200.sqlite',
        'terminasks/notes.txt',
        'other-folder/2026-12-22-081200.sqlite',
        '2026-12-21-081200.sqlite',
      ]),
    ];

    expect(await bucketOn(server).list(exampleKey), [
      copyNamed(_newer),
      copyNamed(_older),
    ]);
  });

  test('a test build has a folder of its own', () async {
    server.replies = [
      listOf(['terminasks/$_newer', 'terminasks/teste/$_older']),
    ];

    final copies = await bucketOn(
      server,
      folder: 'terminasks/teste/',
    ).list(exampleKey);

    expect(copies, [copyNamed(_older)]);
    expect(server.received.last.address, endsWith('terminasks%2Fteste%2F'));
  });

  test('an empty folder has no copies', () async {
    expect(await bucketOn(server).list(exampleKey), isEmpty);
  });

  test('it asks for every page, with what the one before said', () async {
    server.replies = [
      listOf(['terminasks/$_older'], nextToken: 'a+b/c=&amp;d'),
      listOf(['terminasks/$_newer']),
    ];

    expect(await bucketOn(server).list(exampleKey), [
      copyNamed(_newer),
      copyNamed(_older),
    ]);
    expect(server.methods, ['HEAD', 'GET', 'GET']);

    final request = server.received.last;
    expect(request.address, contains('continuation-token=a%2Bb%2Fc%3D%26d'));
    expect(Uri.parse(request.address).queryParameters, {
      'list-type': '2',
      'prefix': 'terminasks/',
      'continuation-token': 'a+b/c=&d',
    });
    expect(
      request.authorization,
      request.authorizationOf(exampleKey, region: 'sa-east-1', now: signedAt),
    );
  });

  test('a refusal says why', () async {
    server.replies = [s3Error(403, 'InvalidAccessKeyId')];

    await expectLater(
      bucketOn(server).list(exampleKey),
      throwsA(isRefused(RefusalCause.unknownKey)),
    );
    expect(server.methods, ['HEAD', 'GET']);
  });

  test('the page of a hotel is not a list', () async {
    server.replies = [hotelPage(200)];

    await expectLater(
      bucketOn(server).list(exampleKey),
      throwsA(isUnreachable),
    );
  });
}
