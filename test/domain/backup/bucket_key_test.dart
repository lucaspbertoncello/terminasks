import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/backup/bucket_key.dart';

import '../../support/backup/example_key.dart';

/// Names that a bucket of the copies may have, and why.
final Map<String, String> _goodBuckets = {
  'words and hyphens': 'copias-do-terminasks',
  'numbers at the ends': '1-copia-2',
  'the fewest letters': 'abc',
  'the most letters': 'a' * 63,
};

/// Names that it may not have, and why.
final Map<String, String> _badBuckets = {
  'a dot': 'copias.terminasks',
  'a capital letter': 'Copias',
  'an accent': 'cópias',
  'an underscore': 'copias_terminasks',
  'a space inside': 'copias terminasks',
  'a hyphen before': '-copias',
  'a hyphen after': 'copias-',
  'a line after': 'copias\n',
  'one letter too few': 'ab',
  'one letter too many': 'a' * 64,
};

const Map<String, String> _badIds = {
  'a small letter': 'AKIAIOSFODNN7EXAMPLe',
  'a hyphen': 'AKIA-EXAMPLE',
  'an accent': 'AKIÁ',
  'a space inside': 'AKIA EXAMPLE',
  'a line after': 'AKIA\n',
};

const Map<String, String> _badSecrets = {
  'a hyphen': 'abc-def',
  'an accent': 'abcdéf',
  'a space inside': 'abc def',
  'a line after': 'abc\n',
};

/// What keeps the example from being a key with these texts in it.
BucketKeyProblem? _problemWith({String? bucket, String? id, String? secret}) {
  return BucketKey.problemOf(
    bucket: bucket ?? exampleKey.bucket,
    id: id ?? exampleKey.id,
    secret: secret ?? exampleKey.secret,
  );
}

/// The example with these texts in it.
BucketKey _keyWith({String? bucket, String? id, String? secret}) {
  return BucketKey(
    bucket: bucket ?? exampleKey.bucket,
    id: id ?? exampleKey.id,
    secret: secret ?? exampleKey.secret,
  );
}

void main() {
  group('the texts of a key', () {
    test('may be the ones that AWS gives', () {
      expect(_problemWith(), isNull);
    });

    test('may have every sign of a secret', () {
      expect(_problemWith(secret: 'azAZ09/+='), isNull);
    });

    for (final MapEntry(key: what, value: name) in _goodBuckets.entries) {
      test('may have a bucket with $what', () {
        expect(_problemWith(bucket: name), isNull);
      });
    }

    for (final MapEntry(key: what, value: name) in _badBuckets.entries) {
      test('may not have a bucket with $what', () {
        expect(_problemWith(bucket: name), BucketKeyProblem.bucketLetters);
      });
    }

    for (final MapEntry(key: what, value: id) in _badIds.entries) {
      test('may not have an id with $what', () {
        expect(_problemWith(id: id), BucketKeyProblem.idLetters);
      });
    }

    for (final MapEntry(key: what, value: secret) in _badSecrets.entries) {
      test('may not have a secret with $what', () {
        expect(_problemWith(secret: secret), BucketKeyProblem.secretLetters);
      });
    }
  });

  group('the first problem', () {
    test('is the first empty text', () {
      expect(
        _problemWith(bucket: '', id: '', secret: ''),
        BucketKeyProblem.bucketMissing,
      );
      expect(_problemWith(id: '', secret: ''), BucketKeyProblem.idMissing);
      expect(_problemWith(secret: ''), BucketKeyProblem.secretMissing);
    });

    test('is an empty text before a wrong letter', () {
      expect(
        _problemWith(bucket: 'A', id: 'a', secret: ''),
        BucketKeyProblem.secretMissing,
      );
    });

    test('is the first text with a wrong letter', () {
      expect(
        _problemWith(bucket: 'A', id: 'a', secret: '-'),
        BucketKeyProblem.bucketLetters,
      );
      expect(_problemWith(id: 'a', secret: '-'), BucketKeyProblem.idLetters);
    });
  });

  test('each problem has its text', () {
    expect(
      {for (final problem in BucketKeyProblem.values) problem: problem.text},
      {
        BucketKeyProblem.bucketMissing: 'falta o bucket',
        BucketKeyProblem.idMissing: 'falta o id da chave',
        BucketKeyProblem.secretMissing: 'falta a chave secreta',
        BucketKeyProblem.bucketLetters:
            'nome de bucket só tem letra minúscula, número e hífen',
        BucketKeyProblem.idLetters:
            'id de chave só tem letra maiúscula e número',
        BucketKeyProblem.secretLetters:
            'chave secreta só tem letra, número, /, + e =',
      },
    );
  });

  test('each problem is of a field', () {
    expect(
      {for (final problem in BucketKeyProblem.values) problem: problem.field},
      {
        BucketKeyProblem.bucketMissing: BucketKeyField.bucket,
        BucketKeyProblem.idMissing: BucketKeyField.id,
        BucketKeyProblem.secretMissing: BucketKeyField.secret,
        BucketKeyProblem.bucketLetters: BucketKeyField.bucket,
        BucketKeyProblem.idLetters: BucketKeyField.id,
        BucketKeyProblem.secretLetters: BucketKeyField.secret,
      },
    );
  });

  test('keys with the same three texts are the same', () {
    expect(_keyWith(), exampleKey);
    expect(_keyWith().hashCode, exampleKey.hashCode);
  });

  test('a key with another text is another', () {
    expect(_keyWith(bucket: 'other'), isNot(exampleKey));
    expect(_keyWith(id: 'OTHER'), isNot(exampleKey));
    expect(_keyWith(secret: 'other'), isNot(exampleKey));
  });

  test('a key only says its bucket', () {
    expect('$exampleKey', 'BucketKey(examplebucket)');
  });
}
