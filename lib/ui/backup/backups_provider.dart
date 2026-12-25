import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/data/backup/backup_folder_provider.dart';
import 'package:terminasks/data/backup/backup_repository_provider.dart';
import 'package:terminasks/data/clock/read_now_provider.dart';
import 'package:terminasks/data/logs/report_error_provider.dart';
import 'package:terminasks/data/shared/write_queue/write_queue_provider.dart';
import 'package:terminasks/domain/backup/backup_copy.dart';
import 'package:terminasks/domain/backup/backup_failure.dart';
import 'package:terminasks/domain/backup/backup_schedule.dart';
import 'package:terminasks/domain/backup/notice/backup_notices.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/ui/backup/backups_state.dart';
import 'package:terminasks/ui/status_bar/failure_notice.dart';
import 'package:terminasks/ui/status_bar/status_message.dart';
import 'package:terminasks/ui/status_bar/status_message_provider.dart';

/// What the app knows about the copies of the data.
final NotifierProvider<BackupsNotifier, BackupsState> backupsProvider =
    NotifierProvider(BackupsNotifier.new);

/// Makes the copy of each day, and tries again while it cannot be made.
class BackupsNotifier extends Notifier<BackupsState> {
  /// How long to wait after a copy that was not made.
  static const Duration _pause = Duration(minutes: 15);

  Timer? _nextTry;
  Future<void>? _underWay;
  bool _isAskedAgain = false;

  /// What the person was already told since the app opened.
  final Set<BackupProblem> _told = {};

  @override
  BackupsState build() {
    ref.onDispose(() => _nextTry?.cancel());
    return BackupsState();
  }

  /// Makes the copy of the day, if it is due. What refuses it goes to the
  /// state, and never to who asked.
  ///
  /// Asked while another is under way, it gives one more turn at the end of
  /// that one: the day may have turned meanwhile.
  Future<void> run() {
    if (_underWay case final underWay?) {
      _isAskedAgain = true;
      return underWay;
    }
    return _underWay = _runWhileAsked();
  }

  Future<void> _runWhileAsked() async {
    do {
      _isAskedAgain = false;
      await _turn();
    } while (_isAskedAgain && ref.mounted);
    _underWay = null;
  }

  Future<void> _turn() async {
    _nextTry?.cancel();
    final known = await _backUp();
    if (known == null || !ref.mounted) {
      return;
    }
    state = known;
    if (known.problem case final problem?) {
      _nextTry = Timer(_pause, run);
      _tell(problem);
    }
  }

  /// Makes the copy, if it is due, and gives what is known then; null when the
  /// app let go of this provider meanwhile.
  Future<BackupsState?> _backUp() async {
    final before = state.onDisk;
    final report = ref.read(reportErrorProvider);
    final List<BackupCopy> copies;
    try {
      copies = await ref.read(backupFolderProvider).list();
    } on Object catch (error, stackTrace) {
      report(error, stackTrace);
      return BackupsState(onDisk: before, problem: _problemOf(error));
    }
    if (!ref.mounted) {
      return null;
    }
    final now = ref.read(readNowProvider)();
    if (!isBackupDue(copies, today: Day.of(now))) {
      return BackupsState(onDisk: await _tidy(copies));
    }
    final BackupCopy? made;
    try {
      made = await _copyAt(now);
    } on Object catch (error) {
      // The queue of writes already reported it.
      return BackupsState(onDisk: copies, problem: _problemOf(error));
    }
    if (!ref.mounted) {
      return null;
    }
    return BackupsState(
      onDisk: made == null ? copies : await _tidy([made, ...copies]..sort()),
    );
  }

  /// Null when there is nothing to copy. In the queue, since SQLite does not
  /// copy a database in the middle of a transaction.
  Future<BackupCopy?> _copyAt(DateTime moment) {
    final repository = ref.read(backupRepositoryProvider);
    final folder = ref.read(backupFolderProvider);
    return ref
        .read(writeQueueProvider)
        .run(() => repository.copyInto(folder, moment: moment));
  }

  /// Takes away what is not to stay, and gives the copies that are left.
  ///
  /// The copy of today is already there: a failure in here is only reported,
  /// and leaves the [known] ones.
  Future<List<BackupCopy>> _tidy(List<BackupCopy> known) async {
    final report = ref.read(reportErrorProvider);
    final folder = ref.read(backupFolderProvider);
    try {
      await folder.tidy();
      return ref.mounted ? await folder.list() : known;
    } on Object catch (error, stackTrace) {
      report(error, stackTrace);
      return known;
    }
  }

  void _tell(BackupProblem problem) {
    if (_told.add(problem)) {
      ref
          .read(statusMessageProvider.notifier)
          .showWhenFree(
            copyFailedText(problem),
            kind: StatusMessageKind.failure,
            duration: failureNotice,
          );
    }
  }
}

BackupProblem _problemOf(Object error) => switch (error) {
  BackupFailure(:final problem) => problem,
  _ => BackupProblem.other,
};
