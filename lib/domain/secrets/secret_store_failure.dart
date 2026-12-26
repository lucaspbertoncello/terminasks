/// What keeps the vault of the system from doing what it was asked.
enum SecretStoreProblem {
  /// The vault said no, or did not answer.
  refused,

  /// The program that talks to the vault is not in this computer: a Linux
  /// without `libsecret-tools`.
  missingProgram,
}

/// Something that was asked of the vault of the system and did not happen.
///
/// It never has the secret, nor anything that a program wrote.
final class SecretStoreFailure implements Exception {
  /// Creates the failure of what [problem] stopped.
  const SecretStoreFailure(this.problem, {this.code});

  /// Why it did not happen.
  final SecretStoreProblem problem;

  /// The number that the system or the program gave, for the log.
  final int? code;

  @override
  String toString() {
    return 'SecretStoreFailure(${[problem.name, ?code].join(', ')})';
  }
}
