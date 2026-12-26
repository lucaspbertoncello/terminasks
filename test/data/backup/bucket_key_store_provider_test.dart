import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/backup/bucket_key_store_provider.dart';
import 'package:terminasks/data/logs/report_error_provider.dart';
import 'package:terminasks/data/secrets/secret_store_provider.dart';

import '../../support/backup/example_key.dart';
import '../../support/fakes/fake_secret_store.dart';
import '../../support/fakes/recorded_errors.dart';

void main() {
  test('the key is kept in the vault of the app, and what goes wrong is told '
      'where the app tells its errors', () async {
    final vault = FakeSecretStore();
    final reported = RecordedErrors();
    final container = ProviderContainer.test(
      overrides: [
        secretStoreProvider.overrideWithValue(vault),
        reportErrorProvider.overrideWithValue(reported.report),
      ],
    );
    final store = container.read(bucketKeyStoreProvider);

    await store.write(exampleKey);
    expect(vault.secret, isNotNull);
    expect(await store.read(), exampleKey);
    expect(reported.errors, isEmpty);

    vault.secret = 'not a key';
    expect(await store.read(), isNull);
    expect(reported.errors, hasLength(1));
  });
}
