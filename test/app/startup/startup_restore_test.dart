import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/app/startup/startup_restore.dart';
import 'package:terminasks/app/startup/startup_result.dart';
import 'package:terminasks/domain/backup/restore_failure.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/ui/status_bar/status_message.dart';

import '../../support/backup/copy_named.dart';
import '../../support/backup/day_copies.dart';
import '../../support/backup/restore_texts.dart';
import '../../support/backup/sample_failures.dart';
import '../../support/fakes/fake_backup_folder.dart';
import '../../support/fakes/recorded_errors.dart';
import '../../support/oracle/measured_moment.dart';
import '../../support/pump/pump_gate.dart';

void main() {
  late FakeBackupFolder folder;
  late RecordedErrors errors;
  late StartupRestore restore;

  setUp(() async {
    folder = FakeBackupFolder();
    errors = RecordedErrors();
    restore = StartupRestore(copyOfYesterday);
    await folder.prepare(copyOfYesterday);
  });

  Future<void> swap({Future<void> Function()? close}) {
    return restore.swap(
      folder,
      close: close ?? () async {},
      moment: measuredMoment,
      report: errors.report,
    );
  }

  /// What is shown of the failure of a load, with its reason.
  String? reasonAfter({bool hasEndedSwap = false}) {
    final shown = restore.shownOf(
      StartupFailed(
        backups: folder,
        reason: brokenDataText,
        hasEndedSwap: hasEndedSwap,
      ),
    );
    return (shown as StartupFailed).reason;
  }

  StatusMessage newsOn(Day today) => restore.news(today: today);

  test('the data are put aside as of the moment of the swap, and the app '
      'says which copy came', () async {
    await swap();

    expect(
      await folder.list(),
      contains(copyNamed('2026-12-24-143600-antes-de-restaurar.sqlite')),
    );
    final news = newsOn(Day(2026, 12, 24));
    expect(news.text, yesterdayRestoredText);
    expect(news.kind, StatusMessageKind.success);
    expect(errors.all, isEmpty);
  });

  test('a copy of another year is told with it', () async {
    await swap();

    expect(newsOn(Day(2027, 1, 2)).text, contains('de 23/12/2026, 08:12 ·'));
  });

  test('what opens after a swap is shown as it came, also when it does '
      'not', () async {
    await swap();

    expect(reasonAfter(), brokenDataText);
  });

  for (final (what, failure, reason) in [
    (
      'that the system refuses',
      const RestoreFailure(RestoreProblem.inUse, cause: 'held'),
      inUseText,
    ),
    ('that finds the disk full', diskFull, 'não há espaço no disco'),
    (
      'that fails as nobody foresaw',
      StateError('nobody foresaw it'),
      'não consegui gravar na pasta dos dados',
    ),
  ]) {
    test('a swap $what is reported, and told with its reason', () async {
      folder.swapFailsWith = failure;

      await swap();

      expect(errors.errors, [failure]);
      final news = newsOn(Day(2026, 12, 24));
      expect(news.text, notSwappedBecause(reason));
      expect(news.kind, StatusMessageKind.failure);
      expect(reasonAfter(), notSwappedBecause(reason));
    });
  }

  test('a database that does not close is not swapped', () async {
    final failure = StateError('it does not close');

    await swap(close: () => Future.error(failure));

    expect(folder.prepared, copyOfYesterday);
    expect(errors.errors, [failure]);
    expect(newsOn(Day(2026, 12, 24)).kind, StatusMessageKind.failure);
  });

  test('a swap that failed and that the opening ended is one that went '
      'well, from then on', () async {
    folder.swapFailsWith = const RestoreFailure(RestoreProblem.inUse);
    await swap();

    expect(reasonAfter(), notSwappedBecause(inUseText));
    expect(reasonAfter(hasEndedSwap: true), brokenDataText);
    expect(newsOn(Day(2026, 12, 24)).text, yesterdayRestoredText);
  });

  test('why it was not swapped takes the place of the reason only in the '
      'first load after it', () async {
    folder.swapFailsWith = const RestoreFailure(RestoreProblem.inUse);
    await swap();

    expect(reasonAfter(), notSwappedBecause(inUseText));
    expect(reasonAfter(), brokenDataText);

    final news = newsOn(Day(2026, 12, 24));
    expect(news.text, notSwappedBecause(inUseText));
  });

  test('the data that opened are shown as they came', () async {
    folder.swapFailsWith = const RestoreFailure(RestoreProblem.inUse);
    await swap();
    final ready = readyStartup();
    addTearDown(ready.database.close);

    expect(restore.shownOf(ready), same(ready));
  });
}
