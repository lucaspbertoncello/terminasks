import 'package:terminasks/data/backup/bucket_key_store.dart';
import 'package:terminasks/domain/backup/bucket_key.dart';

import '../fakes/fake_secret_store.dart';

/// A vault that already has [key].
Future<FakeSecretStore> vaultWith(BucketKey key) async {
  final vault = FakeSecretStore();
  await _storeOf(vault).write(key);
  return vault;
}

/// The key that is in [vault], or null.
Future<BucketKey?> keyIn(FakeSecretStore vault) => _storeOf(vault).read();

BucketKeyStore _storeOf(FakeSecretStore vault) {
  return BucketKeyStore(
    vault,
    report: (error, stack) => throw StateError('The vault has no key: $error'),
  );
}
