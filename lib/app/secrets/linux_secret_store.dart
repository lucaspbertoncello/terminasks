import 'package:terminasks/app/secrets/run_program.dart';
import 'package:terminasks/data/secrets/secret_store.dart';

/// The program of `libsecret-tools`, which talks to the vault of the desktop.
const String _program = 'secret-tool';

/// How the program ends when it finds nothing, and also in an error.
const int _nothingOrError = 1;

/// The Secret Service of Linux, through [_program].
final class LinuxSecretStore implements SecretStore {
  /// Creates the vault for the text of [name].
  const LinuxSecretStore({required this.name, this._run = runProgram});

  /// Under what the text is kept.
  final String name;

  final RunProgram _run;

  List<String> get _place => ['application', name];

  @override
  Future<String?> read() async {
    final (:exitCode, :output, :error) = await _run(_program, [
      'lookup',
      ..._place,
    ]);
    if (exitCode == _nothingOrError && error.isEmpty) {
      return null;
    }
    refuseUnlessZero(exitCode);
    return output;
  }

  @override
  Future<void> write(String secret) async {
    // Without a line at the end: it would go into the secret.
    final (:exitCode, output: _, error: _) = await _run(_program, [
      'store',
      '--label=$name',
      ..._place,
    ], input: secret);
    refuseUnlessZero(exitCode);
  }

  /// Unlocks and looks before it clears: `clear` does not touch what is locked,
  /// and then ends as if there were nothing.
  @override
  Future<void> delete() async {
    final found = await _run(_program, ['search', '--unlock', ..._place]);
    if (found == (exitCode: 0, output: '', error: '')) {
      return;
    }
    refuseUnlessZero(found.exitCode);
    final (:exitCode, output: _, error: _) = await _run(_program, [
      'clear',
      ..._place,
    ]);
    refuseUnlessZero(exitCode);
  }
}
