import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/backup/backup_copy.dart';
import 'package:terminasks/domain/calendar/clock_time.dart';
import 'package:terminasks/domain/calendar/day.dart';

import '../../support/backup/copy_named.dart';

/// Names that are not of a copy, and why.
const Map<String, String> _otherNames = {
  'the database': 'terminasks.sqlite',
  'a copy half done': '2026-12-24-081200.sqlite.parcial',
  'the journal of a copy': '2026-12-24-081200.sqlite-journal',
  'a day that does not exist': '2026-02-30-081200.sqlite',
  'the hour 25': '2026-12-24-250000.sqlite',
  'the minute 60': '2026-12-24-086000.sqlite',
  'the second 60': '2026-12-24-081260.sqlite',
  'a time without the seconds': '2026-12-24-0812.sqlite',
  'another ending': '2026-12-24-081200-outra.sqlite',
  'something before the day': 'a2026-12-24-081200.sqlite',
  'another extension': '2026-12-24-081200.sqlite3',
  'any letter in the place of the dot': '2026-12-24-081200xsqlite',
  'nothing': '',
};

void main() {
  group('a copy made now', () {
    test('has the day and the time in its name', () {
      final copy = BackupCopy.madeAt(DateTime(2026, 12, 24, 8, 12));

      expect(copy.fileName, '2026-12-24-081200.sqlite');
      expect(copy.day, Day(2026, 12, 24));
      expect(copy.time, ClockTime(8, 12));
      expect(copy.isBeforeRestore, isFalse);
    });

    test('says when it is the one before a restore', () {
      final copy = BackupCopy.madeAt(
        DateTime(2026, 12, 23, 9, 40),
        isBeforeRestore: true,
      );

      expect(copy.fileName, '2026-12-23-094000-antes-de-restaurar.sqlite');
      expect(copy.isBeforeRestore, isTrue);
    });

    test('has two digits in each part, and whole seconds', () {
      final copy = BackupCopy.madeAt(DateTime(2026, 1, 2, 3, 4, 5, 999, 999));

      expect(copy.fileName, '2026-01-02-030405.sqlite');
    });
  });

  group('a name', () {
    test('gives the copy back', () {
      final copy = BackupCopy.fromFileName('2026-12-24-081259.sqlite');

      expect(copy, BackupCopy.madeAt(DateTime(2026, 12, 24, 8, 12, 59)));
      expect(copy?.fileName, '2026-12-24-081259.sqlite');
      expect(copy?.day, Day(2026, 12, 24));
      expect(copy?.time, ClockTime(8, 12));
      expect(copy?.isBeforeRestore, isFalse);
    });

    test('gives back the one before a restore', () {
      const name = '2026-12-23-094000-antes-de-restaurar.sqlite';
      final copy = BackupCopy.fromFileName(name);

      expect(copy?.fileName, name);
      expect(copy?.isBeforeRestore, isTrue);
    });

    test('may have a time that this computer skipped', () {
      // On this day New York has no 02:30: its clock jumps from 02:00 to 03:00.
      final copy = BackupCopy.fromFileName('2026-03-08-023000.sqlite');

      expect(copy?.day, Day(2026, 3, 8));
      expect(copy?.time, ClockTime(2, 30));
      expect(copy?.fileName, '2026-03-08-023000.sqlite');
    });

    for (final MapEntry(key: what, value: name) in _otherNames.entries) {
      test('with $what is not of a copy', () {
        expect(BackupCopy.fromFileName(name), isNull);
      });
    }
  });

  test('copies with the same name are the same', () {
    final copy = BackupCopy.madeAt(DateTime(2026, 12, 24, 8, 12));
    final same = copyNamed('2026-12-24-081200.sqlite');

    expect(copy, same);
    expect(copy.hashCode, same.hashCode);
    expect(copy, isNot(copyNamed('2026-12-24-081201.sqlite')));
    expect(
      copy,
      isNot(copyNamed('2026-12-24-081200-antes-de-restaurar.sqlite')),
    );
  });

  test('the newest comes first', () {
    const newestFirst = [
      '2027-01-01-000000.sqlite',
      '2026-12-24-081201.sqlite',
      '2026-12-24-081200.sqlite',
      '2026-12-23-094000-antes-de-restaurar.sqlite',
      '2026-12-23-093959.sqlite',
    ];
    final copies = newestFirst.reversed.map(copyNamed).toList()..sort();

    expect(copies.map((copy) => copy.fileName), newestFirst);
  });
}
