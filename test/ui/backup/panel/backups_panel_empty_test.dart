import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/backup/backup_refusal.dart';
import 'package:terminasks/ui/backup/backups_state.dart';
import 'package:terminasks/ui/backup/bucket_status.dart';

import '../../../support/backup/drawn_backups.dart';
import '../../../support/pump/pump_backups_panel.dart';

const String _whenTheNextComes =
    'nenhuma cópia ainda. a próxima sai quando o app abrir de novo.';

void main() {
  for (final (name, bucket) in [
    ('without a key', const BucketWithoutKey()),
    ('with a bucket that has none', listed(const [])),
  ]) {
    testWidgets('without any copy, $name, says when the next one comes', (
      tester,
    ) async {
      await pumpBackupsPanel(tester, BackupsState(bucket: bucket));

      expect(writtenIn(tester, backupsPart('empty')), _whenTheNextComes);
      expect(backupsPart('copy:0'), findsNothing);
    });
  }

  for (final (name, bucket) in [
    ('the vault did not answer', const BucketLooking()),
    ('S3 is being asked', const BucketLooking(bucket: drawnBucket)),
    ('S3 does not answer', const BucketSilent(bucket: drawnBucket)),
    (
      'S3 said no before the list',
      const BucketClosed(
        bucket: drawnBucket,
        refusal: BackupRefusal(RefusalCause.unknownKey),
      ),
    ),
  ]) {
    testWidgets('while $name, does not say that there is no copy', (
      tester,
    ) async {
      await pumpBackupsPanel(tester, BackupsState(bucket: bucket));

      expect(backupsPart('empty'), findsNothing);
      expect(backupsPart('list'), findsOne);
    });
  }
}
