import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/app/startup/startup_result.dart';
import 'package:terminasks/data/secrets/secret_store_provider.dart';
import 'package:terminasks/data/version/app_build_provider.dart';
import 'package:terminasks/domain/version/app_build.dart';
import 'package:terminasks/ui/backup/backups_provider.dart';
import 'package:terminasks/ui/backup/bucket_status.dart';

import '../../support/backup/backup_scene.dart';
import '../../support/fakes/fake_secret_store.dart';
import '../../support/pump/pump_gate.dart';

void main() {
  final build = AppBuild.named('1.2.0');

  for (final (screen, first) in <(String, StartupResult Function())>[
    ('app', readyStartup),
    ('screen of the data that did not open', () => failedStartup),
  ]) {
    testWidgets('hands the vault and the build to the $screen', (tester) async {
      final vault = FakeSecretStore();

      await pumpGate(tester, first: first(), vault: vault, appBuild: build);
      await tester.pumpAndSettle();

      final container = tester.container();
      expect(container.read(secretStoreProvider), same(vault));
      expect(container.read(appBuildProvider), same(build));
    });
  }

  testWidgets('trying again keeps the vault and the build', (tester) async {
    final vault = FakeSecretStore();
    await pumpGate(
      tester,
      first: failedStartup,
      load: () async => readyStartup(),
      vault: vault,
      appBuild: build,
    );

    await tester.tap(find.text('tentar de novo'));
    await tester.pumpAndSettle();

    final container = tester.container();
    expect(container.read(secretStoreProvider), same(vault));
    expect(container.read(appBuildProvider), same(build));
  });

  testWidgets('with an empty vault and the copy of the day made, the app knows '
      'that there is no key, and says nothing', (tester) async {
    await pumpGate(tester, first: readyStartup());
    await tester.pumpAndSettle();

    expect(
      tester.container().read(backupsProvider).bucket,
      const BucketWithoutKey(),
    );
    expect(find.textContaining('S3'), findsNothing);
    // It is not asked again either: a timer that was left would fail the test.
    await tester.pump(backupPause);
  });
}
