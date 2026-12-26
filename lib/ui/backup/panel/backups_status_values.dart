import 'package:terminasks/domain/backup/backup_copy.dart';
import 'package:terminasks/domain/backup/backup_day_text.dart';
import 'package:terminasks/domain/backup/backup_schedule.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/ui/backup/backups_state.dart';
import 'package:terminasks/ui/backup/bucket_status.dart';
import 'package:terminasks/ui/backup/panel/reason_sentence.dart';

/// What a line of the state says, which is how it is colored.
enum StatusTone {
  /// What there is.
  told,

  /// That there is nothing, or that it is not known.
  missing,

  /// What went wrong.
  failed,
}

/// What a line of the state says, and the bucket written after it when there is
/// one to name.
typedef StatusValue = ({String text, StatusTone tone, String? bucket});

/// What is written at the top of the panel: the two lines, and why S3 said no.
typedef StatusLines = ({
  StatusValue computer,
  StatusValue bucket,
  String? reason,
});

/// What is written at the top of the panel about [state] on [today].
StatusLines statusLines(BackupsState state, {required Day today}) {
  return (
    computer: _computerValue(state, today: today),
    bucket: _bucketValue(state, today: today),
    reason: _refusalText(state, today: today),
  );
}

StatusValue _value(String text, StatusTone tone, {String? bucket}) {
  return (text: text, tone: tone, bucket: bucket);
}

/// The newest of [copies], the newest first, that is not from before a restore.
BackupCopy? _newestDaily(List<BackupCopy> copies) {
  return copies.where((copy) => !copy.isBeforeRestore).firstOrNull;
}

String _when(BackupCopy copy, Day today) {
  return '${backupDayText(copy.day, today: today)}, ${copy.time.code}';
}

StatusValue _computerValue(BackupsState state, {required Day today}) {
  if (state.isFolderUnreadable) {
    return _value('não consegui ler a pasta das cópias', StatusTone.failed);
  }
  if (state.problem case final problem?) {
    return _value('a de hoje falhou: ${problem.text}', StatusTone.failed);
  }
  final newest = _newestDaily(state.onDisk);
  return newest == null
      ? _value('nenhuma cópia ainda', StatusTone.missing)
      : _value(_when(newest, today), StatusTone.told);
}

StatusValue _bucketValue(BackupsState state, {required Day today}) {
  switch (state.bucket) {
    case BucketWithoutKey():
      return _value(
        'sem chave: as cópias ficam só neste disco',
        StatusTone.missing,
      );
    case BucketLooking():
      return _value('vendo o que há no S3…', StatusTone.missing);
    case BucketSilent():
      return _value('sem resposta do S3 agora', StatusTone.missing);
    case BucketClosed(:final bucket):
      return _value(bucket, StatusTone.missing);
    case BucketListed(:final copies, :final bucket):
      final newest = _newestDaily(copies);
      return newest == null
          ? _value('nenhuma cópia ainda · $bucket', StatusTone.missing)
          : _value(_when(newest, today), StatusTone.told, bucket: bucket);
  }
}

// Why S3 said no, as it is written under its line; null when it did not.
String? _refusalText(BackupsState state, {required Day today}) {
  final refusal = state.bucket.refusal;
  if (refusal == null) {
    return null;
  }
  final isTodayLeft = switch (state.bucket) {
    BucketListed(:final copies) => pendingBackups(
      onDisk: state.onDisk,
      inBucket: copies,
      today: today,
    ).any((copy) => copy.day == today),
    _ => false,
  };
  final why = reasonSentence(refusal.text);
  return isTodayLeft ? 'a de hoje não subiu: $why' : why;
}
