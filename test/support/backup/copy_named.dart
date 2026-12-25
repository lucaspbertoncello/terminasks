import 'package:terminasks/domain/backup/backup_copy.dart';

/// The copy with this [name], which has to be of one.
BackupCopy copyNamed(String name) => BackupCopy.fromFileName(name)!;
