import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/app/secrets/linux_secret_store.dart';
import 'package:terminasks/app/secrets/mac_secret_store.dart';
import 'package:terminasks/app/secrets/system_secret_store.dart';
import 'package:terminasks/app/secrets/windows_secret_store.dart';

const String _name = 'terminasks-of-a-test';

void main() {
  // Only which one it is: none of them is asked anything here.
  for (final (system, isItsStore) in [
    (
      'windows',
      isA<WindowsSecretStore>().having((store) => store.name, 'name', _name),
    ),
    (
      'macos',
      isA<MacSecretStore>().having((store) => store.name, 'name', _name),
    ),
    (
      'linux',
      isA<LinuxSecretStore>().having((store) => store.name, 'name', _name),
    ),
  ]) {
    test(
      'in $system, the vault is the one of the system, under the name of the '
      'app',
      () {
        expect(
          systemSecretStore(operatingSystem: system, name: _name),
          isItsStore,
        );
      },
    );
  }
}
