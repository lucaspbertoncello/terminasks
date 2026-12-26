import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/backup/backup_folder_provider.dart';
import 'package:terminasks/domain/backup/backup_copy.dart';
import 'package:terminasks/domain/settings/app_font.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/backup/restore_backup_provider.dart';

import 'pump_day.dart';

/// Prepares [copy] and hands it to the gate that is on the screen, as the
/// panel of the copies does, from an app in this [tone] and [font]. Stops in
/// the first frame after it.
Future<void> askToRestore(
  WidgetTester tester,
  BackupCopy copy, {
  Tone tone = Tone.dark,
  AppFont font = AppFont.geist,
}) async {
  final container = tester.container();
  final restore = container.read(restoreBackupProvider);
  await container.read(backupFolderProvider).prepare(copy);
  unawaited(restore(copy, tone: tone, font: font));
  await tester.pump();
}

/// Restores [copy] and waits until the gate shows what came of it.
Future<void> pumpRestored(WidgetTester tester, BackupCopy copy) async {
  await askToRestore(tester, copy);
  await waitForDatabase(tester);
}
