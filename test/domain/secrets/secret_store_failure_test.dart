import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/secrets/secret_store_failure.dart';

void main() {
  test('a failure of the vault tells its problem, and its code when there is '
      'one', () {
    expect(
      '${const SecretStoreFailure(SecretStoreProblem.refused, code: 1312)}',
      'SecretStoreFailure(refused, 1312)',
    );
    expect(
      '${const SecretStoreFailure(SecretStoreProblem.missingProgram)}',
      'SecretStoreFailure(missingProgram)',
    );
  });
}
