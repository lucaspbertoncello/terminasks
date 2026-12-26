import 'package:terminasks/app/secrets/linux_secret_store.dart';
import 'package:terminasks/app/secrets/mac_secret_store.dart';
import 'package:terminasks/app/secrets/windows_secret_store.dart';
import 'package:terminasks/data/secrets/secret_store.dart';

/// The vault of passwords of this system, for the text of [name].
///
/// Takes the value of `Platform.operatingSystem`, and the name under which the
/// build keeps its data. Nothing touches the vault until it is asked.
SecretStore systemSecretStore({
  required String operatingSystem,
  required String name,
}) {
  return switch (operatingSystem) {
    'windows' => WindowsSecretStore(name: name),
    'macos' => MacSecretStore(name: name),
    _ => LinuxSecretStore(name: name),
  };
}
