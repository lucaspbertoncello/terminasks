import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/backup/backup_copy.dart';
import 'package:terminasks/domain/backup/backup_schedule.dart';
import 'package:terminasks/domain/calendar/day.dart';

import '../../support/backup/copy_named.dart';

/// One copy for each of the first [count] days of December, in order.
List<BackupCopy> _copies(int count, {bool isBeforeRestore = false}) {
  return [for (var day = 1; day <= count; day++) _copy(day, isBeforeRestore)];
}

BackupCopy _copy(int day, bool isBeforeRestore) {
  return BackupCopy.madeAt(
    DateTime(2026, 12, day, 8, 12),
    isBeforeRestore: isBeforeRestore,
  );
}

void main() {
  group('the copy of the day', () {
    final today = Day(2026, 12, 24);

    test('is due when there is no copy', () {
      expect(isBackupDue([], today: today), isTrue);
    });

    test('is due when the last one is of another day', () {
      expect(isBackupDue([_copy(23, false)], today: today), isTrue);
    });

    test('is not due when there is one of today, wherever it is', () {
      final copies = [_copy(23, false), _copy(24, false), _copy(22, false)];

      expect(isBackupDue(copies, today: today), isFalse);
    });

    test('is due when the one of today is the one before a restore', () {
      expect(isBackupDue([_copy(24, true)], today: today), isTrue);
    });
  });

  group('the expired copies', () {
    test('are none up to 14 of each kind', () {
      final copies = [..._copies(14), ..._copies(14, isBeforeRestore: true)];

      expect(expiredBackups(copies), isEmpty);
    });

    test('are the oldest past 14, without counting the ones before a '
        'restore', () {
      final copies = [..._copies(15), ..._copies(3, isBeforeRestore: true)];

      expect(expiredBackups(copies), [_copy(1, false)]);
    });

    test('are the oldest before a restore past 14 of them', () {
      final copies = [..._copies(14), ..._copies(15, isBeforeRestore: true)];

      expect(expiredBackups(copies), [_copy(1, true)]);
    });

    test('are the same in any order, and the list given stays as it was', () {
      final copies = _copies(16)..shuffle(Random(7));
      final before = [...copies];

      expect(
        expiredBackups(copies),
        unorderedEquals([_copy(1, false), _copy(2, false)]),
      );
      expect(copies, before);
    });
  });

  group('the copies to send', () {
    final today = Day(2026, 12, 24);

    test('are the ones that are not in the bucket, the newest first', () {
      final pending = pendingBackups(
        onDisk: [_copy(21, false), _copy(24, false), _copy(22, false)],
        inBucket: [_copy(22, false), _copy(10, false)],
        today: today,
      );

      expect(pending, [_copy(24, false), _copy(21, false)]);
    });

    test('are never the ones from before a restore', () {
      final pending = pendingBackups(
        onDisk: [_copy(23, true), _copy(22, false)],
        inBucket: const [],
        today: today,
      );

      expect(pending, [_copy(22, false)]);
    });

    test('are less than 30 days old', () {
      final last = copyNamed('2026-11-25-000000.sqlite');
      final old = copyNamed('2026-11-24-235959.sqlite');

      final pending = pendingBackups(
        onDisk: [last, old],
        inBucket: const [],
        today: today,
      );

      expect(pending, [last]);
    });

    test('are also the ones of a day that the clock did not reach', () {
      final pending = pendingBackups(
        onDisk: [_copy(25, false)],
        inBucket: const [],
        today: today,
      );

      expect(pending, [_copy(25, false)]);
    });
  });
}
