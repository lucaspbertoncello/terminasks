import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/shared/write_queue/write_queue_provider.dart';
import 'package:terminasks/domain/settings/app_font.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/font/font_provider.dart';
import 'package:terminasks/ui/tone/tone_provider.dart';

import '../../support/backup/backup_scene.dart';
import '../../support/backup/bucket_calls.dart';
import '../../support/backup/day_copies.dart';

void main() {
  testWidgets('a copy on this computer is prepared and handed to the startup, '
      'with nothing asked of S3', (tester) async {
    final scene = await BackupScene.open(copies: [copyOfToday]);
    await scene.look(tester);
    final calls = [...scene.bucket.calls];

    await scene.restore(tester, copyOfToday);

    expect(scene.handed, [
      (copy: copyOfToday, tone: Tone.light, font: AppFont.plex),
    ]);
    expect(scene.folder.prepared, copyOfToday);
    expect(scene.state.copyProblem, isNull);
    expect(scene.bucket.calls, calls);
  });

  testWidgets('the tone and the font go as they are now, and not as the app '
      'opened', (tester) async {
    final scene = await BackupScene.open(copies: [copyOfToday]);
    await scene.look(tester);
    unawaited(scene.container.read(toneProvider.notifier).toggle());
    unawaited(scene.container.read(fontProvider.notifier).use(AppFont.fira));

    await scene.restore(tester, copyOfToday);

    expect(scene.handed, [
      (copy: copyOfToday, tone: Tone.dark, font: AppFont.fira),
    ]);
    await scene.pass(tester, const Duration(seconds: 3));
  });

  testWidgets('a copy that is only in the bucket comes first, and stays on '
      'this computer', (tester) async {
    final scene = await BackupScene.openWithOneInBucket(tester);
    final held = scene.answers.heldCopies[copyOfYesterday] = Completer();

    final restore = scene.backups.restore(
      copyOfYesterday,
      isWanted: () => true,
    );
    await scene.settle(tester);

    expect(scene.state.fetching, copyOfYesterday);
    expect(scene.bucket.calls.last, fetchYesterdayCall);
    expect(scene.folder.prepared, isNull);
    expect(scene.handed, isEmpty);

    held.complete();
    await scene.settle(tester);
    await restore;

    expect(scene.state.fetching, isNull);
    expect(scene.state.onDisk, [copyOfToday, copyOfYesterday]);
    expect(scene.folder.written, [copyOfYesterday]);
    expect(scene.folder.prepared, copyOfYesterday);
    expect(scene.handed.single.copy, copyOfYesterday);
  });

  testWidgets('what was asked to be saved is saved before the startup takes '
      'the copy', (tester) async {
    final scene = await BackupScene.open(copies: [copyOfToday]);
    await scene.look(tester);
    final write = Completer<void>();
    unawaited(scene.container.read(writeQueueProvider).run(() => write.future));

    unawaited(scene.backups.restore(copyOfToday, isWanted: () => true));
    await scene.settle(tester);
    expect(scene.folder.prepared, copyOfToday);
    expect(scene.handed, isEmpty);

    write.complete();
    await scene.settle(tester);
    expect(scene.handed, hasLength(1));
  });
}
