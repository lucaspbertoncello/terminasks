import 'dart:async';
import 'dart:io';

import 'package:terminasks/data/backup/backup_folder.dart';
import 'package:terminasks/domain/backup/backup_copy.dart';
import 'package:terminasks/domain/backup/backup_schedule.dart';
import 'package:terminasks/domain/backup/restore_failure.dart';

import '../backup/day_copies.dart';

/// The folder of the copies, in memory.
///
/// By default it already has the copy of the measured day, at 08:12: there is
/// nothing to do, and no timer is left.
class FakeBackupFolder implements BackupFolder {
  /// Creates a folder that has [copies].
  FakeBackupFolder({List<BackupCopy>? copies})
    : _copies = [
        ...copies ?? [copyOfToday],
      ];

  final List<BackupCopy> _copies;

  BackupCopy? _prepared;

  /// The copy that waits for the place of the database, or null when none does.
  BackupCopy? get prepared => _prepared;

  /// Whether a copy that is put here asks for its file, as one that comes from
  /// the bucket. SQLite, which makes the one of the day, would look for the
  /// folder on the disk.
  bool asksForFiles = false;

  /// What the next copies to be prepared throw, one each, in order.
  final List<Object> prepareFailures = [];

  /// What a copy that is prepared waits for, when it is asked with this here.
  Completer<void>? heldPrepare;

  /// What putting the prepared copy in the place throws, when there is
  /// something.
  Object? swapFailsWith;

  /// What a copy that is put here throws, when there is something.
  Object? failsWith;

  /// What reading the folder throws, when there is something.
  Object? readFailsWith;

  /// What tidying the folder throws, when there is something.
  Object? tidyFailsWith;

  /// What reading the folder starts to throw once it was tidied, when there is
  /// something.
  Object? readAfterTidyFailsWith;

  /// The copies that were put here, in order.
  final List<BackupCopy> written = [];

  /// How many times the folder was tidied.
  int tidied = 0;

  @override
  final File database = File('here/terminasks.sqlite');

  @override
  Future<List<BackupCopy>> list() async {
    if (readFailsWith case final failure?) {
      throw failure;
    }
    return [..._copies]..sort();
  }

  @override
  File fileOf(BackupCopy copy) => File('here/copias/${copy.fileName}');

  @override
  Future<BackupCopy> newCopy(
    DateTime moment, {
    bool isBeforeRestore = false,
  }) async {
    return BackupCopy.madeAt(moment, isBeforeRestore: isBeforeRestore);
  }

  /// Keeps [copy]. Only with [asksForFiles] it asks for its file.
  @override
  Future<void> put(
    BackupCopy copy,
    Future<void> Function(File target) write,
  ) async {
    if (failsWith case final failure?) {
      throw failure;
    }
    if (asksForFiles) {
      await write(fileOf(copy));
    }
    _copies
      ..remove(copy)
      ..add(copy);
    written.add(copy);
  }

  @override
  Future<void> prepare(BackupCopy copy) async {
    if (heldPrepare case final held?) {
      await held.future;
    }
    if (prepareFailures.isNotEmpty) {
      throw prepareFailures.removeAt(0);
    }
    _prepared = copy;
  }

  @override
  Future<void> discard() async => _prepared = null;

  /// Leaves among the copies the one of before the restore. As in the real one,
  /// something has to be prepared.
  @override
  Future<void> swap(DateTime moment) async {
    if (swapFailsWith case final failure?) {
      throw failure;
    }
    if (_prepared == null) {
      throw const RestoreFailure(RestoreProblem.gone);
    }
    _copies.add(await newCopy(moment, isBeforeRestore: true));
    _prepared = null;
  }

  @override
  Future<void> tidy() async {
    if (tidyFailsWith case final failure?) {
      throw failure;
    }
    tidied++;
    expiredBackups(_copies).forEach(_copies.remove);
    readFailsWith ??= readAfterTidyFailsWith;
  }
}
