import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/backup/backup_folder_provider.dart';

import '../../support/providers/expect_given_by_startup.dart';

void main() {
  test('has no folder until the startup gives it one', () {
    expectGivenByStartup(backupFolderProvider);
  });
}
