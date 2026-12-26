import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/backup/backup_copy.dart';
import 'package:terminasks/domain/backup/bucket_failure.dart';
import 'package:terminasks/domain/backup/restore_failure.dart';

import '../../support/backup/backup_scene.dart';
import '../../support/backup/bucket_calls.dart';
import '../../support/backup/day_copies.dart';
import '../../support/backup/sample_failures.dart';

/// A copy that the disk did not let the app prepare.
const RestoreFailure _stopped = RestoreFailure(
  RestoreProblem.folder,
  cause: 'refused',
);

/// The app says that [copy] was not restored because of [text], and changed
/// nothing.
void _expectRefused(BackupScene scene, BackupCopy copy, String text) {
  expect(scene.state.copyProblem, (copy: copy, text: text));
  expect(scene.state.fetching, isNull);
  expect(scene.handed, isEmpty);
  expect(scene.folder.prepared, isNull);
  expect(scene.told, isEmpty);
}

void main() {
  for (final (what, failure, text, isReported) in [
    (
      'that is of a newer version',
      const RestoreFailure(RestoreProblem.newer),
      'esta cópia é de uma versão mais nova do app',
      false,
    ),
    (
      'that the disk stops',
      _stopped,
      'não consegui gravar na pasta dos dados',
      true,
    ),
  ]) {
    testWidgets('a copy $what is refused on its line', (tester) async {
      final scene = await BackupScene.open(copies: [copyOfToday]);
      await scene.look(tester);
      scene.folder.prepareFailures.add(failure);

      await scene.restore(tester, copyOfToday);

      _expectRefused(scene, copyOfToday, text);
      expect(scene.errors.errors, [if (isReported) failure]);
    });
  }

  for (final (what, failure, text) in <(String, BucketFailure, String)>[
    (
      'S3 refuses',
      const BucketRefused(noPermission),
      'a chave não tem permissão nesse bucket',
    ),
    (
      'S3 does not answer about',
      const BucketUnreachable(),
      'sem resposta do S3 agora',
    ),
    (
      'does not come whole',
      const CopyNotFetched(RestoreProblem.incomplete),
      'a cópia não chegou inteira',
    ),
  ]) {
    testWidgets('a copy that $what is refused on its line', (tester) async {
      final scene = await BackupScene.openWithOneInBucket(tester);
      scene.answers.copyFailsWith[copyOfYesterday] = failure;

      await scene.restore(tester, copyOfYesterday);

      _expectRefused(scene, copyOfYesterday, text);
      expect(scene.state.onDisk, [copyOfToday]);
      expect(scene.errors.all, isEmpty);
    });
  }

  for (final (what, failure, text) in [
    ('finds the disk full', diskFull, 'não há espaço no disco'),
    ('finds no folder', noFolder, 'não consegui gravar na pasta dos dados'),
  ]) {
    testWidgets('a copy that comes and $what is refused on its line, and '
        'reported', (tester) async {
      final scene = await BackupScene.openWithOneInBucket(tester);
      scene.folder.failsWith = failure;

      await scene.restore(tester, copyOfYesterday);

      _expectRefused(scene, copyOfYesterday, text);
      expect(scene.errors.errors, [failure]);
    });
  }

  testWidgets('with no key, a copy that is not on this computer is not '
      'there any more', (tester) async {
    final scene = await BackupScene.openWithNoKey(tester);

    await scene.restore(tester, copyOfYesterday);

    _expectRefused(scene, copyOfYesterday, 'esta cópia não está mais lá');
    expect(scene.bucket.calls, isEmpty);
  });

  testWidgets('restoring again takes away what was wrong', (tester) async {
    final scene = await BackupScene.open(copies: [copyOfToday]);
    await scene.look(tester);
    scene.folder.prepareFailures.add(_stopped);
    await scene.restore(tester, copyOfToday);
    expect(scene.state.copyProblem, isNotNull);

    await scene.restore(tester, copyOfToday);

    expect(scene.state.copyProblem, isNull);
    expect(scene.handed, hasLength(1));
  });

  testWidgets('so does looking at the copies again', (tester) async {
    final scene = await BackupScene.open(copies: [copyOfToday]);
    await scene.look(tester);
    scene.folder.prepareFailures.add(_stopped);
    await scene.restore(tester, copyOfToday);
    expect(scene.state.copyProblem, isNotNull);

    await scene.look(tester);

    expect(scene.state.copyProblem, isNull);
  });

  testWidgets('what nobody foresaw goes to who asked, and another restore '
      'may come', (tester) async {
    final scene = await BackupScene.openWithOneInBucket(tester);
    final failure = StateError('nobody foresaw it');
    scene.answers.copyFailsWith[copyOfYesterday] = failure;
    final restore = scene.backups.restore(
      copyOfYesterday,
      isWanted: () => true,
    );
    await expectLater(restore, throwsA(same(failure)));
    expect(scene.state.fetching, isNull);
    expect(scene.bucket.calls.last, fetchYesterdayCall);

    await scene.restore(tester, copyOfToday);

    expect(scene.handed, hasLength(1));
  });
}
