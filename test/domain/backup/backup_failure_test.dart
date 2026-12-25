import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/backup/backup_failure.dart';

void main() {
  test('each problem has its text', () {
    expect(
      {for (final problem in BackupProblem.values) problem: problem.text},
      {
        BackupProblem.diskFull: 'não há espaço no disco',
        BackupProblem.folder: 'não consegui gravar na pasta das cópias',
        BackupProblem.damaged: 'os seus dados têm partes estragadas',
        BackupProblem.other: 'erro inesperado',
      },
    );
  });

  test('a failure tells the problem and its cause', () {
    const cause = FormatException('the first error');
    const failure = BackupFailure(BackupProblem.folder, cause: cause);

    expect(failure.problem, BackupProblem.folder);
    expect(failure.cause, same(cause));
    expect('$failure', allOf(contains('folder'), contains('the first error')));
  });
}
