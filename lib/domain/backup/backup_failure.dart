import 'package:terminasks/domain/backup/restore_failure.dart';

/// What keeps a copy of the data from being made.
enum BackupProblem {
  /// There is no room on the disk.
  diskFull('não há espaço no disco'),

  /// The folder of the copies does not let the app write in it.
  folder('não consegui gravar na pasta das cópias'),

  /// The database has parts that cannot be read.
  damaged('os seus dados têm partes estragadas'),

  /// Anything else.
  other('erro inesperado');

  const BackupProblem(this.text);

  /// What [problem], found in a copy that was just made, says of making it.
  ///
  /// The copy has what the data have: when it is damaged, so are they. Anything
  /// else is about its file, in the folder of the copies.
  factory BackupProblem.ofNewCopy(RestoreProblem problem) => switch (problem) {
    RestoreProblem.damaged || RestoreProblem.newer => damaged,
    RestoreProblem.diskFull => diskFull,
    RestoreProblem.gone ||
    RestoreProblem.incomplete ||
    RestoreProblem.unreachable ||
    RestoreProblem.folder ||
    RestoreProblem.inUse => folder,
  };

  /// How the app tells it to the person.
  final String text;

  /// What it is for a copy on its way to the place of the data, which only the
  /// disk can stop.
  RestoreProblem get whenRestoring => switch (this) {
    diskFull => RestoreProblem.diskFull,
    folder || damaged || other => RestoreProblem.folder,
  };
}

/// A copy that was not made.
final class BackupFailure implements Exception {
  /// Creates the failure of a copy that [cause] stopped.
  const BackupFailure(this.problem, {required this.cause});

  /// Why it was not made, for the person.
  final BackupProblem problem;

  /// The error behind it, for the log.
  final Object cause;

  @override
  String toString() => 'BackupFailure(${problem.name}, cause: $cause)';
}
