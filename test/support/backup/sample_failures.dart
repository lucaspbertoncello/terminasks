import 'package:terminasks/domain/backup/backup_failure.dart';
import 'package:terminasks/domain/backup/backup_refusal.dart';

/// A copy that found the disk full.
const BackupFailure diskFull = BackupFailure(
  BackupProblem.diskFull,
  cause: 'full',
);

/// A copy that found no folder to go to.
const BackupFailure noFolder = BackupFailure(
  BackupProblem.folder,
  cause: 'gone',
);

/// S3 does not know the id of the key.
const BackupRefusal unknownKey = BackupRefusal(RefusalCause.unknownKey);

/// S3 does not let the key do what was asked.
const BackupRefusal noPermission = BackupRefusal(RefusalCause.noPermission);

/// What the person is told of [diskFull].
const String diskFullText =
    'não consegui fazer a cópia de hoje: não há espaço no disco';

/// What the person is told of [noFolder].
const String noFolderText =
    'não consegui fazer a cópia de hoje: '
    'não consegui gravar na pasta das cópias';
