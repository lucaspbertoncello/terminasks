import 'dart:async';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/backup/backup_bucket_provider.dart';
import 'package:terminasks/data/clock/read_now_provider.dart';
import 'package:terminasks/data/version/app_build_provider.dart';
import 'package:terminasks/domain/version/app_build.dart';

import '../../support/backup/bucket_replies.dart';
import '../../support/backup/bucket_server.dart';
import '../../support/backup/day_copies.dart';
import '../../support/backup/example_key.dart';
import '../../support/backup/is_bucket_failure.dart';
import '../../support/http/hold_after.dart';

/// Takes every connection to [_port], in this computer, whatever the address:
/// nothing gets out of it.
final class _OnlyHere extends HttpOverrides {
  _OnlyHere(this._port);

  final int _port;

  @override
  HttpClient createHttpClient(SecurityContext? context) {
    return super.createHttpClient(context)
      ..connectionFactory = (_, _, _) =>
          Socket.startConnect(InternetAddress.loopbackIPv4, _port);
  }
}

void main() {
  late BucketServer server;

  setUp(() async {
    server = await BucketServer.start();
    final here = server.addressOf(bucket: '', region: '');
    final before = HttpOverrides.current;
    HttpOverrides.global = _OnlyHere(here.port);
    addTearDown(() => HttpOverrides.global = before);
  });

  ProviderContainer open(AppBuild build) {
    return ProviderContainer.test(
      overrides: [
        appBuildProvider.overrideWithValue(build),
        readNowProvider.overrideWithValue(
          () => DateTime.utc(2026, 12, 24, 11, 12, 34),
        ),
      ],
    );
  }

  for (final (build, folder, prefix) in [
    (AppBuild.named('1.2.0'), 'terminasks/', 'terminasks%2F'),
    (const AppBuild.test(), 'terminasks/teste/', 'terminasks%2Fteste%2F'),
  ]) {
    test('the copies are in S3, in $folder, asked by the clock of the '
        'app', () async {
      server.replies = [
        listOf(['$folder${copyOfToday.fileName}']),
      ];
      final bucket = open(build).read(backupBucketProvider);

      expect(await bucket.list(exampleKey), [copyOfToday]);

      final [region, list] = server.received;
      expect(
        region.headers['host'],
        'examplebucket.s3.us-east-1.amazonaws.com',
      );
      expect(list.headers['host'], 'examplebucket.s3.sa-east-1.amazonaws.com');
      expect(list.address, '/?list-type=2&prefix=$prefix');
      expect(list.headers['x-amz-date'], '20261224T111234Z');
    });
  }

  test('what is under way ends when the app lets go of it', () async {
    final written = Completer<void>();
    server.replies = [holdAfter('HTTP/1.1 200 OK\r\n', written: written)];
    final container = open(const AppBuild.test());
    final ended = expectLater(
      container
          .read(backupBucketProvider)
          .list(exampleKey)
          .timeout(const Duration(seconds: 5)),
      throwsA(isUnreachable),
    );
    await written.future;

    container.dispose();

    await ended;
  });
}
