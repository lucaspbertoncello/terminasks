import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/data/backup/bucket_key_store.dart';
import 'package:terminasks/data/logs/report_error_provider.dart';
import 'package:terminasks/data/secrets/secret_store_provider.dart';

/// The key of the bucket, in the vault of the system.
final Provider<BucketKeyStore> bucketKeyStoreProvider = Provider(
  (ref) => BucketKeyStore(
    ref.watch(secretStoreProvider),
    report: ref.watch(reportErrorProvider),
  ),
);
