import 'dart:ui' show Color;

import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/backup/backup_failure.dart';
import 'package:terminasks/domain/backup/backup_refusal.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/backup/backups_state.dart';
import 'package:terminasks/ui/backup/bucket_status.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';
import 'package:terminasks/ui/theme/terminal_colors.dart';

import '../../../support/backup/copy_named.dart';
import '../../../support/backup/drawn_backups.dart';
import '../../../support/look/written_pieces.dart';
import '../../../support/pump/pump_backups_panel.dart';

final TerminalColors _colors = clayPalette(Tone.dark);

/// The stretches of the part [name], each with its color.
List<(String, Color?)> _pieces(WidgetTester tester, String name) {
  return [
    for (final (text, color, _) in writtenPieces(tester, backupsPart(name)))
      (text, color),
  ];
}

void main() {
  testWidgets('tells that S3 does not answer, and of the copies only that they '
      'are on the computer', (tester) async {
    await pumpBackupsPanel(
      tester,
      BackupsState(
        onDisk: drawnOnDisk,
        bucket: const BucketSilent(bucket: drawnBucket),
      ),
    );

    expect(_pieces(tester, 'state:1'), [
      ('sem resposta do S3 agora', _colors.fg3),
    ]);
    expect(writtenIn(tester, copyPart(0, 'where')), 'no computador');
  });

  testWidgets('tells that the bucket has no copy yet', (tester) async {
    await pumpBackupsPanel(
      tester,
      BackupsState(onDisk: [todayCopy], bucket: listed(const [])),
    );

    expect(_pieces(tester, 'state:1'), [
      ('nenhuma cópia ainda · $drawnBucket', _colors.fg3),
    ]);
  });

  testWidgets('the name of the bucket is faint after the time of its newest '
      'copy', (tester) async {
    await pumpBackupsPanel(tester, drawnBackups('backups'));

    expect(_pieces(tester, 'state:1'), [
      ('hoje, 08:12', _colors.fg),
      (' · $drawnBucket', _colors.fg3),
    ]);
  });

  testWidgets('with nothing on the computer and nothing wrong, says that there '
      'is no copy yet', (tester) async {
    await pumpBackupsPanel(
      tester,
      BackupsState(bucket: const BucketWithoutKey()),
    );

    expect(_pieces(tester, 'state:0'), [('nenhuma cópia ainda', _colors.fg3)]);
  });

  testWidgets('before the vault answers, has no field and no way to change the '
      'key', (tester) async {
    await pumpBackupsPanel(tester, BackupsState(onDisk: [todayCopy]));

    expect(_pieces(tester, 'state:1'), [
      ('vendo o que há no S3…', _colors.fg3),
    ]);
    expect(backupsPart('bucketField'), findsNothing);
    expect(backupsPart('save'), findsNothing);
    expect(backupsPart('change'), findsNothing);
  });

  testWidgets('tells that the folder could not be read, and does not say that '
      'there is no copy', (tester) async {
    await pumpBackupsPanel(
      tester,
      BackupsState(
        isFolderUnreadable: true,
        problem: BackupProblem.folder,
        bucket: const BucketWithoutKey(),
      ),
    );

    expect(_pieces(tester, 'state:0'), [
      ('não consegui ler a pasta das cópias', _colors.red),
    ]);
    expect(backupsPart('empty'), findsNothing);
    expect(backupsPart('list'), findsOne);
  });

  testWidgets('the copy of before a restore does not count in the two lines of '
      'the state', (tester) async {
    final latest = copyNamed('2026-12-24-120000-antes-de-restaurar.sqlite');
    await pumpBackupsPanel(
      tester,
      BackupsState(
        onDisk: [latest, todayCopy],
        bucket: listed([latest, todayCopy]),
      ),
    );

    expect(writtenIn(tester, backupsPart('state:0')), 'hoje, 08:12');
    expect(
      writtenIn(tester, backupsPart('state:1')),
      'hoje, 08:12 · $drawnBucket',
    );
  });

  group('the reason under S3', () {
    const refusal = BackupRefusal(RefusalCause.noPermission);
    const alone = 'a chave não tem permissão nesse bucket.';
    const ofToday =
        'a de hoje não subiu: a chave não tem permissão nesse bucket.';
    final sentToday = listed([todayCopy], refusal: refusal);
    final notSent = listed([yesterdayCopy], refusal: refusal);
    final before = copyNamed('2026-12-24-120000-antes-de-restaurar.sqlite');

    for (final (name, state, reason) in [
      (
        'says that the one of today did not go up',
        BackupsState(onDisk: [todayCopy], bucket: notSent),
        ofToday,
      ),
      (
        'is only why, once the one of today is there',
        BackupsState(onDisk: [before, todayCopy], bucket: sentToday),
        alone,
      ),
      (
        'is only why, without a copy of today on the computer',
        BackupsState(onDisk: [before, yesterdayCopy], bucket: notSent),
        alone,
      ),
      (
        'is only why, when the one that did not go up is an older one',
        BackupsState(onDisk: [todayCopy, tuesdayCopy], bucket: sentToday),
        alone,
      ),
      (
        'is only why, when S3 did not say what it has',
        BackupsState(
          onDisk: [todayCopy],
          bucket: const BucketClosed(bucket: drawnBucket, refusal: refusal),
        ),
        alone,
      ),
    ]) {
      testWidgets(name, (tester) async {
        await pumpBackupsPanel(tester, state);

        expect(_pieces(tester, 'reason'), [(reason, _colors.red)]);
      });
    }

    testWidgets('is not there when S3 refused nothing', (tester) async {
      await pumpBackupsPanel(tester, drawnBackups('backups'));

      expect(backupsPart('reason'), findsNothing);
    });
  });
}
