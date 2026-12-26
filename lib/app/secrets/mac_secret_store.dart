import 'package:terminasks/app/secrets/run_program.dart';
import 'package:terminasks/data/secrets/secret_store.dart';

/// The program of the Mac that talks to its Keychain.
const String _program = 'security';

/// How the program ends when there is nothing with the name.
const int _nothing = 44;

/// What goes in a command of the program without quotes, and stays one word.
final RegExp _oneWord = RegExp(r'^[A-Za-z0-9_=-]+$');

/// The Keychain of the Mac, through [_program].
final class MacSecretStore implements SecretStore {
  /// Creates the vault for the text of [name], which is one word.
  const MacSecretStore({required this.name, this._run = runProgram});

  /// Under what the text is kept.
  final String name;

  final RunProgram _run;

  List<String> get _place => ['-a', name, '-s', name];

  @override
  Future<String?> read() async {
    final (:exitCode, :output, error: _) = await _run(_program, [
      'find-generic-password',
      ..._place,
      '-w',
    ]);
    if (exitCode == _nothing) {
      return null;
    }
    refuseUnlessZero(exitCode);
    // The program ends the line, and that is not of the text.
    return output.endsWith('\n')
        ? output.substring(0, output.length - 1)
        : output;
  }

  @override
  Future<void> write(String secret) async {
    if (!_oneWord.hasMatch(secret)) {
      // Without the text, which an ArgumentError.value would show.
      throw ArgumentError('The text is not one word', 'secret');
    }
    // The program reads the command from its input: in its arguments, the
    // secret would be seen. Without the end of the line it does nothing, and
    // says that all went well.
    final command = ['add-generic-password', '-U', ..._place, '-w', secret];
    final (:exitCode, output: _, error: _) = await _run(_program, [
      '-i',
    ], input: '${command.join(' ')}\n');
    refuseUnlessZero(exitCode);
  }

  @override
  Future<void> delete() async {
    final (:exitCode, output: _, error: _) = await _run(_program, [
      'delete-generic-password',
      ..._place,
    ]);
    if (exitCode != _nothing) {
      refuseUnlessZero(exitCode);
    }
  }
}
