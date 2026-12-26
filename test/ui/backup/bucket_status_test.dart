import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/backup/backup_refusal.dart';
import 'package:terminasks/ui/backup/bucket_status.dart';

import '../../support/backup/day_copies.dart';

const BackupRefusal _noBucket = BackupRefusal(RefusalCause.noBucket);
const BackupRefusal _wrongClock = BackupRefusal(RefusalCause.wrongClock);

/// One of each kind, and what sets two of the same kind apart. All of them made
/// again in each call.
List<BucketStatus> _all() => [
  // Not const: two that are the same object would be equal anyway.
  // ignore: prefer_const_constructors
  BucketWithoutKey(),
  for (final name in [null, 'one', 'two']) BucketLooking(bucket: name),
  for (final name in ['one', 'two']) ...[
    BucketSilent(bucket: name),
    for (final refusal in [_noBucket, _wrongClock])
      BucketClosed(bucket: name, refusal: refusal),
    for (final refusal in [null, _noBucket])
      BucketListed(bucket: name, copies: [copyOfToday], refusal: refusal),
  ],
  BucketListed(bucket: 'one', copies: const []),
  BucketListed(bucket: 'one', copies: [copyOfToday, copyOfYesterday]),
];

void main() {
  test('one is equal to another that says the same, and to no other', () {
    final some = _all();
    final others = _all();

    for (final (at, status) in some.indexed) {
      for (final (otherAt, other) in others.indexed) {
        expect(status == other, at == otherAt, reason: '$status and $other');
      }
      expect(status.hashCode, others[at].hashCode);
    }
  });

  test('a list does not change with the one it was made of', () {
    final copies = [copyOfToday];
    final listed = BucketListed(bucket: 'one', copies: copies);

    copies.clear();

    expect(listed.copies, [copyOfToday]);
    expect(listed.copies.clear, throwsUnsupportedError);
  });
}
