import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/backup/bucket_key_store.dart';
import 'package:terminasks/data/logs/error_entry.dart';
import 'package:terminasks/data/secrets/secret_store.dart';
import 'package:terminasks/domain/backup/bucket_key.dart';
import 'package:terminasks/domain/secrets/secret_store_failure.dart';

import '../../support/backup/example_key.dart';
import '../../support/fakes/fake_secret_store.dart';
import '../../support/fakes/recorded_errors.dart';
import '../../support/secrets/is_secret_store_failure.dart';

/// Another key: of the example, with another bucket.
final BucketKey _otherKey = BucketKey(
  bucket: 'otherbucket',
  id: exampleKey.id,
  secret: exampleKey.secret,
);

/// The three texts of the example, as they go in the JSON.
final Map<String, Object?> _fields = {
  'bucket': exampleKey.bucket,
  'id': exampleKey.id,
  'secret': exampleKey.secret,
};

String _packed(Object? json) => base64Url.encode(utf8.encode(jsonEncode(json)));

/// What may be in the vault and is not a key.
final Map<String, String> _notKeys = {
  'nothing written': '',
  'a text that is not in base64': 'not a key: ${exampleKey.secret}',
  'bytes that are not a text': base64Url.encode([0xff, 0xfe, 0xfd]),
  'a text that is not a JSON': base64Url.encode(
    utf8.encode('{"secret": ${exampleKey.secret}'),
  ),
  'a list': _packed([..._fields.values]),
  for (final field in _fields.keys) ...{
    'a key without the $field': _packed({..._fields}..remove(field)),
    'a key with a number in the $field': _packed({..._fields, field: 7}),
    'a key with nothing in the $field': _packed({..._fields, field: ''}),
    'a key with a space in the $field': _packed({
      ..._fields,
      field: '${_fields[field]} ',
    }),
  },
};

/// A vault that says yes and keeps [kept], whatever it is given.
final class _DeafVault implements SecretStore {
  _DeafVault(this.kept);

  final String? kept;

  @override
  Future<String?> read() async => kept;

  @override
  Future<void> write(String secret) async {}

  @override
  Future<void> delete() async {}
}

void main() {
  late FakeSecretStore vault;
  late RecordedErrors reported;
  late BucketKeyStore store;

  setUp(() {
    vault = FakeSecretStore();
    reported = RecordedErrors();
    store = BucketKeyStore(vault, report: reported.report);
  });

  /// What was told, in each way that the app has of writing it.
  String told() => [
    for (final (error, stack) in reported.all) ...[
      '$error',
      errorEntry(error, stack),
    ],
  ].join('\n');

  test('an empty vault has no key, and that is not an error', () async {
    expect(await store.read(), isNull);
    expect(reported.errors, isEmpty);
  });

  test('the key comes back as it was kept', () async {
    await store.write(exampleKey);

    expect(await store.read(), exampleKey);
    expect(reported.errors, isEmpty);
  });

  test('another key takes the place of the first', () async {
    await store.write(exampleKey);
    await store.write(_otherKey);

    expect(await store.read(), _otherKey);
  });

  test('the vault gets one text, which any program takes without quotes, with '
      'the three of the key', () async {
    await store.write(exampleKey);

    final text = vault.secret ?? '';
    expect(text, matches(RegExp(r'^[A-Za-z0-9_=-]+$')));
    expect(jsonDecode(utf8.decode(base64Url.decode(text))), _fields);
  });

  test('the key leaves the vault when it is deleted', () async {
    await store.write(exampleKey);

    await store.delete();

    expect(vault.secret, isNull);
    expect(await store.read(), isNull);
  });

  for (final MapEntry(key: name, value: text) in _notKeys.entries) {
    test('$name is no key, and the log tells it without the text', () async {
      vault.secret = text;

      expect(await store.read(), isNull);

      expect(reported.errors, hasLength(1));
      expect(told(), startsWith('FormatException'));
      expect(told(), contains('bucket_key_store.dart'));
      for (final hidden in [exampleKey.secret, exampleKey.id, text]) {
        expect(hidden.isNotEmpty && told().contains(hidden), isFalse);
      }
    });
  }

  test(
    'a vault that does not answer has no key, and the log tells it',
    () async {
      vault
        ..secret = _packed(_fields)
        ..failure = const SecretStoreFailure(
          SecretStoreProblem.refused,
          code: 1312,
        );

      expect(await store.read(), isNull);

      expect(reported.errors, [isVaultRefusal(code: 1312)]);
      expect(told(), contains('SecretStoreFailure refused 1312\n'));
    },
  );

  test(
    'what the vault refuses to keep or to delete goes to who asked',
    () async {
      vault.failure = const SecretStoreFailure(
        SecretStoreProblem.missingProgram,
      );
      final isMissing = isSecretStoreFailure(SecretStoreProblem.missingProgram);

      await expectLater(store.write(exampleKey), throwsA(isMissing));
      await expectLater(store.delete(), throwsA(isMissing));

      expect(reported.errors, isEmpty);
    },
  );

  for (final (name, kept) in [
    ('nothing', null),
    ('another key', _packed({..._fields, 'bucket': 'otherbucket'})),
    ('a piece of the key', _packed(_fields).substring(0, 100)),
  ]) {
    test(
      'a vault that keeps $name in the place of the key refused it',
      () async {
        final deaf = BucketKeyStore(_DeafVault(kept), report: reported.report);

        await expectLater(deaf.write(exampleKey), throwsA(isVaultRefusal()));
      },
    );
  }
}
