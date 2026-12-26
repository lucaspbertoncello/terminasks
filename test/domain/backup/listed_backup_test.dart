import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/backup/backup_copy.dart';
import 'package:terminasks/domain/backup/listed_backup.dart';

import '../../support/backup/copy_named.dart';

final BackupCopy _today = copyNamed('2026-12-24-081200.sqlite');
final BackupCopy _before = copyNamed(
  '2026-12-23-094000-antes-de-restaurar.sqlite',
);
final BackupCopy _yesterday = copyNamed('2026-12-23-075800.sqlite');
final BackupCopy _old = copyNamed('2026-12-21-100500.sqlite');

ListedBackup _line(BackupCopy copy, {required bool? isInBucket}) {
  return ListedBackup(copy: copy, isOnDisk: true, isInBucket: isInBucket);
}

List<String> _wheres(
  List<BackupCopy> onDisk, {
  required List<BackupCopy>? inBucket,
}) {
  final lines = listedBackups(onDisk: onDisk, inBucket: inBucket);
  return [for (final line in lines) '${line.copy.time.code} ${line.where}'];
}

void main() {
  test('puts each copy of the two places in one line, the newest first', () {
    final lines = listedBackups(
      onDisk: [_yesterday, _before],
      inBucket: [_old, _today, _yesterday],
    );

    expect(
      [for (final line in lines) line.copy],
      [_today, _before, _yesterday, _old],
    );
  });

  test('one that was asked for has a line wherever it is, and only one', () {
    for (final inBucket in [
      null,
      <BackupCopy>[],
      [_old],
    ]) {
      final lines = listedBackups(
        onDisk: [_today],
        inBucket: inBucket,
        asked: [_old, _today],
      );

      expect(
        [for (final line in lines) line.copy],
        [_today, _old],
        reason: '$inBucket',
      );
      expect(lines.last.isOnDisk, isFalse);
      expect(lines.last.isInBucket, inBucket?.contains(_old));
    }
  });

  test('says where each copy is', () {
    expect(_wheres([_today, _yesterday], inBucket: [_today, _old]), [
      '08:12 no computador e no S3',
      '07:58 só no computador',
      '10:05 só no S3',
    ]);
  });

  test('without knowing what the bucket has, says only that a copy is on the '
      'computer', () {
    final lines = listedBackups(onDisk: [_today], inBucket: null);

    expect(lines, [_line(_today, isInBucket: null)]);
    expect(lines.single.where, 'no computador');
  });

  test('a bucket with nothing, as without a key, leaves the copy only on the '
      'computer', () {
    expect(_wheres([_today], inBucket: const []), ['08:12 só no computador']);
  });

  test('a copy of before a restore never says that it may be in S3', () {
    for (final inBucket in [
      null,
      <BackupCopy>[],
      [_before],
    ]) {
      expect(_wheres([_before], inBucket: inBucket), [
        '09:40 antes de restaurar · só no computador',
      ], reason: '$inBucket');
    }
  });

  test('two lines are the same with the same copy in the same places', () {
    expect(_line(_today, isInBucket: true), _line(_today, isInBucket: true));
    expect(
      _line(_today, isInBucket: true).hashCode,
      _line(_today, isInBucket: true).hashCode,
    );
    for (final other in [
      _line(_today, isInBucket: false),
      _line(_today, isInBucket: null),
      _line(_old, isInBucket: true),
      ListedBackup(copy: _today, isOnDisk: false, isInBucket: true),
    ]) {
      expect(other, isNot(_line(_today, isInBucket: true)), reason: '$other');
    }
  });
}
