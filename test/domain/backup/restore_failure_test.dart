import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/backup/restore_failure.dart';

void main() {
  test('each problem has its text', () {
    expect(
      {for (final problem in RestoreProblem.values) problem: problem.text},
      {
        RestoreProblem.damaged: 'esta cópia está estragada',
        RestoreProblem.newer: 'esta cópia é de uma versão mais nova do app',
        RestoreProblem.gone: 'esta cópia não está mais lá',
        RestoreProblem.incomplete: 'a cópia não chegou inteira',
        RestoreProblem.unreachable: 'sem resposta do S3 agora',
        RestoreProblem.diskFull: 'não há espaço no disco',
        RestoreProblem.folder: 'não consegui gravar na pasta dos dados',
        RestoreProblem.inUse: 'outro programa está usando o arquivo',
      },
    );
  });

  test('a failure tells its problem', () {
    const failure = RestoreFailure(RestoreProblem.newer);

    expect(failure.problem, RestoreProblem.newer);
    expect(failure.cause, isNull);
    expect('$failure', 'RestoreFailure(newer)');
  });

  test('one that the disk stopped also tells its cause', () {
    const cause = FormatException('the first error');
    const failure = RestoreFailure(RestoreProblem.folder, cause: cause);

    expect(failure.cause, same(cause));
    expect('$failure', allOf(contains('folder'), contains('the first error')));
  });
}
