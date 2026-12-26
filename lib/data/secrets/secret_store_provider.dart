import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/data/secrets/secret_store.dart';

/// The vault of passwords of the system. The startup gives it, so that no test
/// reaches the one of the computer it runs on.
final Provider<SecretStore> secretStoreProvider = Provider(
  (ref) => throw UnimplementedError('The startup gives the vault.'),
);
