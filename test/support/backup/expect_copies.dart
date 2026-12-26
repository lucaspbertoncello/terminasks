import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/backup/backup_copy.dart';
import 'package:terminasks/domain/backup/backup_failure.dart';
import 'package:terminasks/ui/backup/backups_provider.dart';

/// The app knows of the copies [onDisk], in this order, and of the [problem] of
/// the one of today, or of none. What it knows of the bucket does not count.
void expectCopies(
  ProviderContainer container,
  List<BackupCopy> onDisk, {
  BackupProblem? problem,
}) {
  final state = container.read(backupsProvider);
  expect(state.onDisk, onDisk);
  expect(state.problem, problem);
}
