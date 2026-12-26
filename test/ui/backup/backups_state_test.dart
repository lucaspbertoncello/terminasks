import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/backup/backup_failure.dart';
import 'package:terminasks/domain/backup/bucket_key.dart';
import 'package:terminasks/ui/backup/backups_state.dart';
import 'package:terminasks/ui/backup/bucket_status.dart';

import '../../support/backup/day_copies.dart';

void main() {
  test('knows of no copy, no problem and no bucket at the start', () {
    final state = BackupsState();

    expect(state.onDisk, isEmpty);
    expect(state.problem, isNull);
    expect(state.bucket, const BucketLooking());
    expect(state.isFolderUnreadable, isFalse);
    expect(state.isChecking, isFalse);
    expect(state.keyProblem, isNull);
    expect(state.isRestoring, isFalse);
    expect(state.fetching, isNull);
    expect(state.copyProblem, isNull);
  });

  BackupsState create() => BackupsState(
    onDisk: [copyOfToday, copyOfYesterday],
    problem: BackupProblem.diskFull,
    bucket: const BucketSilent(bucket: 'examplebucket'),
    isFolderUnreadable: true,
    isChecking: true,
    keyProblem: (text: 'falta o bucket', field: BucketKeyField.bucket),
    isRestoring: true,
    fetching: copyOfToday,
    copyProblem: (copy: copyOfYesterday, text: 'esta cópia está estragada'),
  );

  test('two with the same of everything are equal', () {
    expect(create(), create());
    expect(create().hashCode, create().hashCode);
    expect(create().copyWith(), create());
  });

  for (final (what, other) in [
    ('the copies', create().copyWith(onDisk: [copyOfToday])),
    (
      'the order of the copies',
      create().copyWith(onDisk: [copyOfYesterday, copyOfToday]),
    ),
    ('the problem', create().copyWith(problem: () => BackupProblem.folder)),
    ('having a problem', create().copyWith(problem: () => null)),
    ('the bucket', create().copyWith(bucket: const BucketWithoutKey())),
    ('the folder', create().copyWith(isFolderUnreadable: false)),
    ('the check', create().copyWith(isChecking: false)),
    (
      'the problem of the key',
      create().copyWith(
        keyProblem: () => (text: 'falta o bucket', field: null),
      ),
    ),
    ('having a problem of the key', create().copyWith(keyProblem: () => null)),
    ('the restore', create().copyWith(isRestoring: false)),
    ('the copy on its way', create().copyWith(fetching: () => copyOfYesterday)),
    ('having one on its way', create().copyWith(fetching: () => null)),
    (
      'the copy with a problem',
      create().copyWith(
        copyProblem: () =>
            (copy: copyOfToday, text: 'esta cópia está estragada'),
      ),
    ),
    (
      'the problem of a copy',
      create().copyWith(
        copyProblem: () => (copy: copyOfYesterday, text: 'outro'),
      ),
    ),
    ('having a copy with one', create().copyWith(copyProblem: () => null)),
  ]) {
    test('two that differ in $what are not equal', () {
      expect(create(), isNot(other));
      expect(other, isNot(create()));
    });
  }

  test('tells the copy on its way, and the one with a problem', () {
    expect('${create()}', contains('fetching: $copyOfToday'));
    expect(
      '${create()}',
      contains('copyProblem: $copyOfYesterday, esta cópia está estragada'),
    );
  });

  test('does not change with the list it was made of', () {
    final copies = [copyOfToday];
    final state = BackupsState(onDisk: copies);

    copies.clear();

    expect(state.onDisk, [copyOfToday]);
    expect(state.onDisk.clear, throwsUnsupportedError);
  });
}
