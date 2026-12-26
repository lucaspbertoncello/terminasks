/// What keeps a copy from taking the place of the data.
enum RestoreProblem {
  /// The copy has parts that cannot be read, or is not of this app.
  damaged('esta cópia está estragada'),

  /// A newer version of the app made the copy.
  newer('esta cópia é de uma versão mais nova do app'),

  /// The copy is not in S3 nor on the computer any more.
  gone('esta cópia não está mais lá'),

  /// What came from S3 is not what went there.
  incomplete('a cópia não chegou inteira'),

  /// S3 did not answer.
  unreachable('sem resposta do S3 agora'),

  /// There is no room on the disk.
  diskFull('não há espaço no disco'),

  /// The folder of the data does not let the app write in it.
  folder('não consegui gravar na pasta dos dados'),

  /// Another program holds the file of the data.
  inUse('outro programa está usando o arquivo');

  const RestoreProblem(this.text);

  /// How the app tells it to the person.
  final String text;
}

/// A copy that was not restored.
final class RestoreFailure implements Exception {
  /// Creates the failure of a restore that [problem] stopped, with the [cause]
  /// behind it, when there is one.
  const RestoreFailure(this.problem, {this.cause});

  /// Why it was not restored, for the person.
  final RestoreProblem problem;

  /// The error behind it, for the log. Null when there is none: something is
  /// wrong with the copy itself.
  final Object? cause;

  @override
  String toString() {
    final reason = cause == null ? '' : ', cause: $cause';
    return 'RestoreFailure(${problem.name}$reason)';
  }
}
