import 'package:terminasks/domain/backup/backup_copy.dart';

/// One line of the list of the copies: a copy and where it is.
final class ListedBackup {
  /// Creates the line of [copy].
  const ListedBackup({
    required this.copy,
    required this.isOnDisk,
    required this.isInBucket,
  });

  /// The copy.
  final BackupCopy copy;

  /// Whether it is in the folder of this computer.
  final bool isOnDisk;

  /// Whether it is in S3; null while it is not known what the bucket has.
  final bool? isInBucket;

  /// How the app tells where it is.
  // One of before a restore never goes to S3.
  String get where => switch ((isOnDisk, isInBucket)) {
    _ when copy.isBeforeRestore => 'antes de restaurar · só no computador',
    (_, null) => 'no computador',
    (true, true) => 'no computador e no S3',
    (true, false) => 'só no computador',
    (false, _) => 'só no S3',
  };

  @override
  bool operator ==(Object other) {
    return other is ListedBackup &&
        other.copy == copy &&
        other.isOnDisk == isOnDisk &&
        other.isInBucket == isInBucket;
  }

  @override
  int get hashCode => Object.hash(copy, isOnDisk, isInBucket);

  @override
  String toString() {
    return 'ListedBackup($copy, onDisk: $isOnDisk, inBucket: $isInBucket)';
  }
}

/// The lines of the copies that are [onDisk] or [inBucket], the newest first.
/// [inBucket] is null while it is not known what the bucket has. One that the
/// person [asked] for has its line also when it is in neither.
List<ListedBackup> listedBackups({
  required List<BackupCopy> onDisk,
  required List<BackupCopy>? inBucket,
  List<BackupCopy> asked = const [],
}) {
  final here = onDisk.toSet();
  final there = inBucket?.toSet();
  final all = {...here, ...?there, ...asked}.toList()..sort();
  return [
    for (final copy in all)
      ListedBackup(
        copy: copy,
        isOnDisk: here.contains(copy),
        isInBucket: there?.contains(copy),
      ),
  ];
}
