import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/backup/backup_copy.dart';
import 'package:terminasks/domain/backup/bucket_key.dart';
import 'package:terminasks/domain/settings/app_font.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/backup/backups_provider.dart';
import 'package:terminasks/ui/backup/backups_state.dart';
import 'package:terminasks/ui/backup/restore_backup_provider.dart';
import 'package:terminasks/ui/font/initial_font_provider.dart';
import 'package:terminasks/ui/status_bar/status_message_provider.dart';
import 'package:terminasks/ui/tone/initial_tone_provider.dart';

import '../fakes/fake_backup_bucket.dart';
import '../fakes/fake_backup_folder.dart';
import '../fakes/fake_secret_store.dart';
import '../fakes/recorded_errors.dart';
import '../pump/pump_until_done.dart';
import 'backup_container.dart';
import 'day_copies.dart';
import 'example_key.dart';
import 'vault_with.dart';

/// How long the app waits to try again a copy that was not made or not sent.
const Duration backupPause = Duration(minutes: 15);

/// How long the bar says that a key was saved, or forgotten.
const Duration keyNotice = Duration(milliseconds: 2600);

/// What the startup was given to restore.
typedef HandedCopy = ({BackupCopy copy, Tone tone, AppFont font});

/// The app with one task, its copies and its bucket, in the light tone and in
/// IBM Plex Mono.
final class BackupScene {
  BackupScene._(
    this.folder,
    this.vault,
    this.bucket,
    this.errors,
    this.container,
    this.handed,
  );

  /// Opens the app. It leaves with the test, or when [container] is disposed.
  ///
  /// By default there is only the copy of the day before the measured one: the
  /// one of today is due. With [hasKey], the [exampleKey] is in the vault.
  static Future<BackupScene> open({
    List<BackupCopy>? copies,
    bool hasKey = true,
  }) async {
    final errors = RecordedErrors();
    final folder = FakeBackupFolder(copies: copies ?? [copyOfYesterday]);
    final vault = hasKey ? await vaultWith(exampleKey) : FakeSecretStore();
    final bucket = FakeBackupBucket();
    final handed = <HandedCopy>[];
    final container = await backupContainer(
      folder,
      errors: errors,
      vault: vault,
      bucket: bucket,
      overrides: [
        initialToneProvider.overrideWithValue(Tone.light),
        initialFontProvider.overrideWithValue(AppFont.plex),
        restoreBackupProvider.overrideWithValue((
          copy, {
          required tone,
          required font,
        }) async {
          handed.add((copy: copy, tone: tone, font: font));
        }),
      ],
    );
    final scene = BackupScene._(
      folder,
      vault,
      bucket,
      errors,
      container,
      handed,
    );
    container.listen(statusMessageProvider, (_, message) {
      if (message != null) {
        scene.told.add(message.text);
      }
    });
    return scene;
  }

  /// Opens the app with the copy of today and no key, and looks at the copies.
  static Future<BackupScene> openWithNoKey(WidgetTester tester) async {
    final scene = await open(copies: [copyOfToday], hasKey: false);
    await scene.look(tester);
    return scene;
  }

  /// Opens the app with the copy of today on this computer and the one of the
  /// day before only in the bucket, and looks at the copies.
  static Future<BackupScene> openWithOneInBucket(WidgetTester tester) async {
    final scene = await open(copies: [copyOfToday]);
    scene.folder.asksForFiles = true;
    scene.answers.copies.add(copyOfYesterday);
    await scene.look(tester);
    return scene;
  }

  /// Where the copies go.
  final FakeBackupFolder folder;

  /// Where the key is.
  final FakeSecretStore vault;

  /// Where the copies are sent.
  final FakeBackupBucket bucket;

  /// What the app reported.
  final RecordedErrors errors;

  /// The providers of the app.
  final ProviderContainer container;

  /// What the startup was given to restore, in order.
  final List<HandedCopy> handed;

  /// What the status bar said, in order.
  final List<String> told = [];

  /// What S3 answers to the [exampleKey].
  BucketAnswers get answers => bucket.answersTo(exampleKey);

  /// Who is asked for things.
  BackupsNotifier get backups => container.read(backupsProvider.notifier);

  /// What the app knows about the copies.
  BackupsState get state => container.read(backupsProvider);

  /// Asks for the copy of the day, and waits for the end of it.
  Future<void> run(WidgetTester tester) => pumpUntilDone(tester, backups.run);

  /// Looks at the copies, as the panel does, and waits for the end of it.
  Future<void> look(WidgetTester tester) => pumpUntilDone(tester, backups.look);

  /// Restores [copy], as who does not give it up, and waits for the end of it.
  Future<void> restore(WidgetTester tester, BackupCopy copy) {
    return pumpUntilDone(
      tester,
      () => backups.restore(copy, isWanted: () => true),
    );
  }

  /// Saves the texts of [key], as who typed them.
  Future<bool> save(BucketKey key) {
    return backups.saveKey(bucket: key.bucket, id: key.id, secret: key.secret);
  }

  /// Lets [time] go by, and what it started end.
  Future<void> pass(WidgetTester tester, Duration time) async {
    await tester.pump(time);
    await settle(tester);
  }

  /// Lets end what does not wait for the clock.
  Future<void> settle(WidgetTester tester) async {
    for (var turn = 0; turn < 10; turn++) {
      await tester.pump(Duration.zero);
    }
  }
}
