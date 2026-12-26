import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/backup/backup_failure.dart';
import 'package:terminasks/domain/backup/backup_refusal.dart';
import 'package:terminasks/domain/backup/notice/backup_notices.dart';
import 'package:terminasks/domain/backup/restore_failure.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/secrets/secret_store_failure.dart';

import '../../../support/backup/copy_named.dart';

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

  test('copies that S3 does not take are told with its reason', () {
    expect(
      copiesRefusedText(const BackupRefusal(RefusalCause.noBucket)),
      'as cópias não estão subindo: esse bucket não existe',
    );
    expect(
      copiesRefusedText(
        const BackupRefusal(RefusalCause.other, code: 'InvalidRequest'),
      ),
      'as cópias não estão subindo: o S3 recusou (InvalidRequest)',
    );
  });

  test('a key that the vault did not keep is told with its reason', () {
    expect(SecretStoreProblem.values.map(keyNotSavedText), [
      'não consegui guardar no cofre do sistema',
      'falta instalar o libsecret-tools para guardar a chave',
    ]);
  });

  for (final (what, name, moment) in [
    ('of this year', '2026-12-24-081259.sqlite', '24/12, 08:12'),
    ('of another year', '2025-12-22-083100.sqlite', '22/12/2025, 08:31'),
    ('of a day with one digit', '2026-01-02-000500.sqlite', '02/01, 00:05'),
  ]) {
    test('a copy $what that was restored is told with when it was made', () {
      expect(
        restoredText(copyNamed(name), today: Day(2026, 12, 24)),
        'restaurei a cópia de $moment · a de agora ficou guardada',
      );
    });
  }

  test('data that did not give their place to a copy are told with the '
      'reason', () {
    expect(
      notSwappedText(RestoreProblem.inUse),
      'não consegui trocar: outro programa está usando o arquivo · '
      'os seus dados continuam como estavam',
    );
  });

  test('the rest is always said in the same way', () {
    expect(noBucketKeyText, 'sem cópia de segurança no S3 · :copia');
    expect(keySavedText, 'chave do S3 guardada');
    expect(
      keySavedUncheckedText,
      'chave do S3 guardada, sem rede para conferir',
    );
    expect(keyForgottenText, 'chave do S3 esquecida');
    expect(keyNotForgottenText, 'não consegui tirar do cofre do sistema');
  });
}
