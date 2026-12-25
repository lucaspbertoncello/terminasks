import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/backup/backup_failure.dart';
import 'package:terminasks/ui/backup/backups_state.dart';

import '../../support/backup/day_copies.dart';

void main() {
  test('knows of no copy and no problem at the start', () {
    final state = BackupsState();

    expect(state.onDisk, isEmpty);
    expect(state.problem, isNull);
  });

  test('two with the same copies and problem are equal', () {
    BackupsState create() => BackupsState(
      onDisk: [copyOfToday, copyOfYesterday],
      problem: BackupProblem.diskFull,
    );

    expect(create(), create());
    expect(create().hashCode, create().hashCode);
  });

  for (final (what, other) in [
    ('the copies', BackupsState(onDisk: [copyOfToday])),
    (
      'the order of the copies',
      BackupsState(onDisk: [copyOfYesterday, copyOfToday]),
    ),
    (
      'the problem',
      BackupsState(
        onDisk: [copyOfToday, copyOfYesterday],
        problem: BackupProblem.folder,
      ),
    ),
  ]) {
    test('two that differ in $what are not equal', () {
      expect(
        BackupsState(onDisk: [copyOfToday, copyOfYesterday]),
        isNot(other),
      );
    });
  }

  test('does not change with the list it was made of', () {
    final copies = [copyOfToday];
    final state = BackupsState(onDisk: copies);

    copies.clear();

    expect(state.onDisk, [copyOfToday]);
    expect(state.onDisk.clear, throwsUnsupportedError);
  });
}
