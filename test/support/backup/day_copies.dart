import 'package:terminasks/domain/backup/backup_copy.dart';

import 'copy_named.dart';

/// The copy that the app makes at the measured moment.
final BackupCopy copyMadeNow = copyNamed('2026-12-24-143600.sqlite');

/// One that was made in the morning of the measured day.
final BackupCopy copyOfToday = copyNamed('2026-12-24-081200.sqlite');

/// One of the day before the measured one.
final BackupCopy copyOfYesterday = copyNamed('2026-12-23-081200.sqlite');
