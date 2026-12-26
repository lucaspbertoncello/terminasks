import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:terminasks/data/backup/backup_bucket_provider.dart';
import 'package:terminasks/data/backup/backup_folder_provider.dart';
import 'package:terminasks/data/secrets/secret_store_provider.dart';
import 'package:terminasks/domain/backup/backup_copy.dart';
import 'package:terminasks/domain/settings/app_font.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/backup/restore_backup_provider.dart';

import '../fakes/fake_backup_bucket.dart';
import '../fakes/fake_backup_folder.dart';
import '../fakes/fake_secret_store.dart';
import 'example_key.dart';
import 'vault_with.dart';

/// What the startup was given to restore.
typedef HandedCopy = ({BackupCopy copy, Tone tone, AppFont font});

/// All that the copies of an app need of what is outside of it, in memory.
final class FakeBackups {
  /// By default the folder has the copy of the measured day, the vault is empty
  /// and the bucket takes everything: nothing is due, and nothing is asked of
  /// the network.
  FakeBackups({
    FakeBackupFolder? folder,
    FakeSecretStore? vault,
    FakeBackupBucket? bucket,
    List<HandedCopy>? handed,
  }) : folder = folder ?? FakeBackupFolder(),
       vault = vault ?? FakeSecretStore(),
       bucket = bucket ?? FakeBackupBucket(),
       handed = handed ?? [];

  /// Where the copies go.
  final FakeBackupFolder folder;

  /// Where the key is.
  final FakeSecretStore vault;

  /// Where the copies are sent.
  final FakeBackupBucket bucket;

  /// What the startup was given to restore, in order.
  final List<HandedCopy> handed;

  /// With the [exampleKey] in the vault, the copies [onDisk] in the folder, or
  /// the one of the measured day, and the ones [inBucket] there.
  static Future<FakeBackups> withKey({
    List<BackupCopy>? onDisk,
    List<BackupCopy> inBucket = const [],
  }) async {
    final backups = FakeBackups(
      folder: FakeBackupFolder(copies: onDisk)..asksForFiles = true,
      vault: await vaultWith(exampleKey),
    );
    backups.answers.copies.addAll(inBucket);
    return backups;
  }

  /// What S3 answers to the [exampleKey].
  BucketAnswers get answers => bucket.answersTo(exampleKey);

  /// These in the place of the ones of the app.
  List<Override> get overrides => [
    backupFolderProvider.overrideWithValue(folder),
    secretStoreProvider.overrideWithValue(vault),
    backupBucketProvider.overrideWith((ref) {
      ref.onDispose(bucket.close);
      return bucket;
    }),
    restoreBackupProvider.overrideWithValue((
      copy, {
      required tone,
      required font,
    }) async {
      handed.add((copy: copy, tone: tone, font: font));
    }),
  ];
}
