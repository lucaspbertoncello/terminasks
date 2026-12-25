import 'package:terminasks/domain/backup/backup_failure.dart';

/// Says that the copy of today was not made because of [problem], as `não
/// consegui fazer a cópia de hoje: não há espaço no disco`.
String copyFailedText(BackupProblem problem) {
  return 'não consegui fazer a cópia de hoje: ${problem.text}';
}
