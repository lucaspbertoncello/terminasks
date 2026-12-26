@Tags(['vault'])
library;

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/app/secrets/system_secret_store.dart';

/// Two texts with every kind of letter that the app writes, as long as a key.
final String _first = 'First_text-01${'aZ09' * 60}==';
final String _second = 'Second_text-2${'9zA0' * 40}=';

void main() {
  test(
    'the vault of the system keeps a text, changes it and forgets it',
    () async {
      // Asking for the skipped tests is not enough to touch the vault of a person.
      if (Platform.environment['GITHUB_ACTIONS'] != 'true') {
        fail(
          'This test writes in the vault of the computer: only GitHub runs it',
        );
      }
      final vault = systemSecretStore(
        operatingSystem: Platform.operatingSystem,
        name: 'terminasks-vault-test',
      );
      addTearDown(vault.delete);
      expect(await vault.read(), isNull);

      await vault.write(_first);
      expect(await vault.read(), _first);

      await vault.write(_second);
      expect(await vault.read(), _second);

      await vault.delete();
      expect(await vault.read(), isNull);
      // There is nothing there any more, and that is not a failure.
      await vault.delete();
    },
    // More than the 2 minutes that a program has: its refusal comes first.
    timeout: const Timeout(Duration(minutes: 3)),
  );
}
