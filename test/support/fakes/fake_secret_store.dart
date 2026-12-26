import 'package:terminasks/data/secrets/secret_store.dart';
import 'package:terminasks/domain/secrets/secret_store_failure.dart';

/// A vault in memory, which starts empty.
final class FakeSecretStore implements SecretStore {
  /// What is in the vault, or null when there is nothing.
  String? secret;

  /// While it is there, every call throws it and changes nothing.
  SecretStoreFailure? failure;

  @override
  Future<String?> read() async {
    _failIfTold();
    return secret;
  }

  @override
  Future<void> write(String secret) async {
    _failIfTold();
    this.secret = secret;
  }

  @override
  Future<void> delete() async {
    _failIfTold();
    secret = null;
  }

  void _failIfTold() {
    if (failure case final failure?) {
      throw failure;
    }
  }
}
