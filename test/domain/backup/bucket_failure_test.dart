import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/backup/backup_refusal.dart';
import 'package:terminasks/domain/backup/bucket_failure.dart';
import 'package:terminasks/domain/backup/restore_failure.dart';

void main() {
  test('each failure tells what happened', () {
    const refusal = BackupRefusal(RefusalCause.wrongClock);

    expect(
      '${const BucketRefused(refusal)}',
      'BucketRefused(BackupRefusal(wrongClock))',
    );
    expect('${const BucketUnreachable()}', 'BucketUnreachable()');
    expect(
      '${const CopyNotFetched(RestoreProblem.gone)}',
      'CopyNotFetched(gone)',
    );
  });
}
