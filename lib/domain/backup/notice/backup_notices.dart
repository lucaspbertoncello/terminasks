import 'package:terminasks/domain/backup/backup_copy.dart';
import 'package:terminasks/domain/backup/backup_failure.dart';
import 'package:terminasks/domain/backup/backup_refusal.dart';
import 'package:terminasks/domain/backup/restore_failure.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/calendar/day_text.dart';
import 'package:terminasks/domain/secrets/secret_store_failure.dart';

/// Said when the copy of the day was made and there is no key of the bucket.
const String noBucketKeyText = 'sem cópia de segurança no S3 · :copia';

/// Said when the data were not in their place, and there are copies of them.
const String lostDataText =
    'não achei os seus dados e comecei do zero · as cópias estão em :copia';

/// Said when S3 took a new key, and the vault has it.
const String keySavedText = 'chave do S3 guardada';

/// Said when the vault has a new key that S3 did not answer about.
const String keySavedUncheckedText =
    'chave do S3 guardada, sem rede para conferir';

/// Said when the key left the vault.
const String keyForgottenText = 'chave do S3 esquecida';

/// Why the key is still in the vault.
const String keyNotForgottenText = 'não consegui tirar do cofre do sistema';

/// Says that the copy of today was not made because of [problem], as `não
/// consegui fazer a cópia de hoje: não há espaço no disco`.
String copyFailedText(BackupProblem problem) {
  return 'não consegui fazer a cópia de hoje: ${problem.text}';
}

/// Says that S3 does not take the copies because of [refusal], as `as cópias
/// não estão subindo: esse bucket não existe`.
String copiesRefusedText(BackupRefusal refusal) {
  return 'as cópias não estão subindo: ${refusal.text}';
}

/// Why the vault did not keep a new key.
String keyNotSavedText(SecretStoreProblem problem) => switch (problem) {
  SecretStoreProblem.refused => 'não consegui guardar no cofre do sistema',
  SecretStoreProblem.missingProgram =>
    'falta instalar o libsecret-tools para guardar a chave',
};

/// Says that [copy] took the place of the data, as `restaurei a cópia de 24/12,
/// 08:12 · a de agora ficou guardada`. One that is not of the year of [today]
/// has its year too.
String restoredText(BackupCopy copy, {required Day today}) {
  final Day(:year) = copy.day;
  final day = dayMonthDigits(copy.day);
  final date = year == today.year ? day : '$day/$year';
  return 'restaurei a cópia de $date, ${copy.time.code} · '
      'a de agora ficou guardada';
}

/// Says that no copy took the place of the data because of [problem], as `não
/// consegui trocar: não há espaço no disco · os seus dados continuam como
/// estavam`.
String notSwappedText(RestoreProblem problem) {
  return 'não consegui trocar: ${problem.text} · '
      'os seus dados continuam como estavam';
}
