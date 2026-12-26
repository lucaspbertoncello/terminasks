import 'dart:convert';

import 'package:terminasks/data/logs/report_error_provider.dart';
import 'package:terminasks/data/secrets/secret_store.dart';
import 'package:terminasks/domain/backup/bucket_key.dart';
import 'package:terminasks/domain/secrets/secret_store_failure.dart';

/// The names of the three texts in the vault. Another version of the app reads
/// them: they do not change.
const String _bucket = 'bucket';
const String _id = 'id';
const String _secret = 'secret';

/// The key of the bucket in the vault: the three texts in one, so that they
/// never come apart.
final class BucketKeyStore {
  /// Creates the place of the key in [_vault]. What keeps it from being read is
  /// told to [_report].
  const BucketKeyStore(this._vault, {required this._report});

  final SecretStore _vault;
  final ReportError _report;

  /// The key that is there, or null.
  ///
  /// Null also when the vault does not answer, or when what is there is not a
  /// key: the log tells it.
  Future<BucketKey?> read() async {
    final String? text;
    try {
      text = await _vault.read();
    } on SecretStoreFailure catch (failure, stackTrace) {
      _report(failure, stackTrace);
      return null;
    }
    if (text == null) {
      return null;
    }
    final key = _unpacked(text);
    if (key == null) {
      // An error of its own: the one of who read the text would have it inside.
      _report(
        const FormatException('What is in the vault is not a key'),
        StackTrace.current,
      );
    }
    return key;
  }

  /// Keeps [key], in the place of the one that was there.
  ///
  /// It reads it back: when what is there is another thing, the vault refused.
  Future<void> write(BucketKey key) async {
    final text = _packed(key);
    await _vault.write(text);
    if (await _vault.read() != text) {
      throw const SecretStoreFailure(SecretStoreProblem.refused);
    }
  }

  /// Takes the key out of the vault.
  Future<void> delete() => _vault.delete();
}

/// The three texts of [key] in one, with only what [SecretStore.write] takes.
String _packed(BucketKey key) {
  final json = jsonEncode({
    _bucket: key.bucket,
    _id: key.id,
    _secret: key.secret,
  });
  return base64Url.encode(utf8.encode(json));
}

/// The key inside [text], or null when it is not one.
BucketKey? _unpacked(String text) {
  final Object? json;
  try {
    json = jsonDecode(utf8.decode(base64Url.decode(text)));
  } on FormatException {
    return null;
  }
  return switch (json) {
    {
      _bucket: final String bucket,
      _id: final String id,
      _secret: final String secret,
    }
        when BucketKey.problemOf(bucket: bucket, id: id, secret: secret) ==
            null =>
      BucketKey(bucket: bucket, id: id, secret: secret),
    _ => null,
  };
}
