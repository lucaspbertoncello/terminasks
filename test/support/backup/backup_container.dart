import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/data/backup/backup_folder.dart';
import 'package:terminasks/data/backup/backup_folder_provider.dart';
import 'package:terminasks/data/logs/report_error_provider.dart';
import 'package:terminasks/domain/tasks/task.dart';

import '../database/board_container.dart';
import '../fakes/recorded_errors.dart';
import '../tasks/sample_task.dart';

/// The providers of the app over a database with [tasks], one when they are not
/// given, whose copies go to [folder].
///
/// The clock stands at the measured moment. What the app reports goes to
/// [errors], when they are given.
Future<ProviderContainer> backupContainer(
  BackupFolder folder, {
  List<Task>? tasks,
  RecordedErrors? errors,
}) {
  return boardContainer(
    tasks: tasks ?? [sampleTask()],
    overrides: [
      backupFolderProvider.overrideWithValue(folder),
      reportErrorProvider.overrideWithValue(
        (errors ?? RecordedErrors()).report,
      ),
    ],
  );
}
