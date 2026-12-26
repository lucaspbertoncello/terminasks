import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/secrets/secret_store_failure.dart';

/// The vault did not do it because of [problem], with this [code] or with none.
Matcher isSecretStoreFailure(SecretStoreProblem problem, {int? code}) {
  return isA<SecretStoreFailure>()
      .having((failure) => failure.problem, 'problem', problem)
      .having((failure) => failure.code, 'code', code);
}

/// The vault said no, with this [code] or with none.
Matcher isVaultRefusal({int? code}) {
  return isSecretStoreFailure(SecretStoreProblem.refused, code: code);
}
