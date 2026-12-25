import 'package:terminasks/domain/calendar/clock_time.dart';
import 'package:terminasks/domain/calendar/day.dart';

/// A copy of the data. Its name says when it was made, on the clock of the
/// computer that made it.
final class BackupCopy implements Comparable<BackupCopy> {
  /// The copy made at [moment], in whole seconds and in the zone it is in.
  factory BackupCopy.madeAt(DateTime moment, {bool isBeforeRestore = false}) {
    return BackupCopy._(
      day: Day.of(moment),
      time: ClockTime(moment.hour, moment.minute),
      second: moment.second,
      isBeforeRestore: isBeforeRestore,
    );
  }

  const BackupCopy._({
    required this.day,
    required this.time,
    required this._second,
    required this.isBeforeRestore,
  });

  static const String _beforeRestore = '-antes-de-restaurar';
  static const String _extension = '.sqlite';
  static const int _lastSecond = 59;

  static final RegExp _format = RegExp(
    r'^(\d{4}-\d{2}-\d{2})-(\d{2})(\d{2})(\d{2})'
    '($_beforeRestore)?${RegExp.escape(_extension)}\$',
  );

  /// Reads a [fileName], or returns null when [name] is of something else.
  // Not through DateTime: the copy may come from a computer in another zone,
  // with a time that the clock of this one skipped.
  static BackupCopy? fromFileName(String name) {
    final match = _format.firstMatch(name);
    if (match == null) {
      return null;
    }
    final day = Day.tryParse('${match[1]}');
    final time = ClockTime.tryParse('${match[2]}:${match[3]}');
    final second = int.parse('${match[4]}');
    if (day == null || time == null || second > _lastSecond) {
      return null;
    }
    return BackupCopy._(
      day: day,
      time: time,
      second: second,
      isBeforeRestore: match[5] != null,
    );
  }

  /// The day it was made.
  final Day day;

  /// The time it was made, without the seconds.
  final ClockTime time;

  final int _second;

  /// Whether it is what a restore took out of the way.
  final bool isBeforeRestore;

  /// The name of its file, on the disk and in S3, as `2026-12-24-081200.sqlite`
  /// or `2026-12-23-094000-antes-de-restaurar.sqlite`.
  String get fileName {
    final digits =
        '${time.code.replaceAll(':', '')}${'$_second'.padLeft(2, '0')}';
    return '$day-$digits${isBeforeRestore ? _beforeRestore : ''}$_extension';
  }

  /// Puts the newest first.
  @override
  int compareTo(BackupCopy other) => other.fileName.compareTo(fileName);

  @override
  bool operator ==(Object other) {
    return other is BackupCopy && other.fileName == fileName;
  }

  @override
  int get hashCode => fileName.hashCode;

  @override
  String toString() => fileName;
}
