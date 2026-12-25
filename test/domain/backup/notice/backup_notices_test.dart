import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/backup/backup_failure.dart';
import 'package:terminasks/domain/backup/notice/backup_notices.dart';

void main() {
  test('a copy that failed is told with its reason', () {
    expect(BackupProblem.values.map(copyFailedText), [
      'não consegui fazer a cópia de hoje: não há espaço no disco',
      'não consegui fazer a cópia de hoje: '
          'não consegui gravar na pasta das cópias',
      'não consegui fazer a cópia de hoje: '
          'os seus dados têm partes estragadas',
      'não consegui fazer a cópia de hoje: erro inesperado',
    ]);
  });
}
