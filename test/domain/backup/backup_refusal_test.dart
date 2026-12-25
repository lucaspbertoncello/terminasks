import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/backup/backup_refusal.dart';
import 'package:terminasks/domain/backup/bucket_key.dart';

/// One refusal of each cause.
const List<BackupRefusal> _refusals = [
  BackupRefusal(RefusalCause.noBucket),
  BackupRefusal(RefusalCause.unknownKey),
  BackupRefusal(RefusalCause.wrongSecret),
  BackupRefusal(RefusalCause.noPermission),
  BackupRefusal(RefusalCause.wrongClock),
  BackupRefusal(RefusalCause.other, code: 'InvalidRequest'),
];

void main() {
  test('each cause has its text', () {
    expect(
      {for (final refusal in _refusals) refusal.cause: refusal.text},
      {
        RefusalCause.noBucket: 'esse bucket não existe',
        RefusalCause.unknownKey: 'o S3 não conhece este id de chave',
        RefusalCause.wrongSecret: 'a chave secreta não é a deste id',
        RefusalCause.noPermission: 'a chave não tem permissão nesse bucket',
        RefusalCause.wrongClock: 'o relógio do computador está errado',
        RefusalCause.other: 'o S3 recusou (InvalidRequest)',
      },
    );
  });

  test('each cause points at the field it speaks of', () {
    expect(
      {for (final refusal in _refusals) refusal.cause: refusal.field},
      {
        RefusalCause.noBucket: BucketKeyField.bucket,
        RefusalCause.unknownKey: BucketKeyField.id,
        RefusalCause.wrongSecret: BucketKeyField.secret,
        RefusalCause.noPermission: BucketKeyField.bucket,
        RefusalCause.wrongClock: null,
        RefusalCause.other: null,
      },
    );
  });

  test('two refusals are the same when the cause and the code are', () {
    BackupRefusal other(String code) {
      return BackupRefusal(RefusalCause.other, code: code);
    }

    expect(other('SlowDown'), other('SlowDown'));
    expect(other('SlowDown').hashCode, other('SlowDown').hashCode);
    expect(other('SlowDown'), isNot(other('InvalidRequest')));
    expect(_refusals.toSet(), hasLength(_refusals.length));
  });

  test('says its cause and its code', () {
    expect('${_refusals.first}', 'BackupRefusal(noBucket)');
    expect('${_refusals.last}', 'BackupRefusal(other, InvalidRequest)');
  });
}
