import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/backup/backup_failure.dart';
import 'package:terminasks/domain/backup/backup_refusal.dart';
import 'package:terminasks/domain/backup/notice/backup_notices.dart';
import 'package:terminasks/domain/secrets/secret_store_failure.dart';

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
