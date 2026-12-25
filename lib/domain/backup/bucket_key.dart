/// What opens the bucket of the copies. It never says its secret.
final class BucketKey {
  /// Creates the key of the three texts, which have no [problemOf].
  const BucketKey({
    required this.bucket,
    required this.id,
    required this.secret,
  });

  /// From 3 to 63, with no hyphen at the ends. No dot either: the address of a
  /// bucket with one breaks the certificate of S3.
  static final RegExp _bucketFormat = RegExp(
    r'^[a-z0-9][a-z0-9-]{1,61}[a-z0-9]$',
  );
  static final RegExp _idFormat = RegExp(r'^[A-Z0-9]+$');
  static final RegExp _secretFormat = RegExp(r'^[A-Za-z0-9/+=]+$');

  /// What keeps the three texts, already trimmed, from being a key: the first
  /// one, in the order of [BucketKeyProblem]. Null when nothing does.
  static BucketKeyProblem? problemOf({
    required String bucket,
    required String id,
    required String secret,
  }) {
    return switch ((bucket, id, secret)) {
      ('', _, _) => BucketKeyProblem.bucketMissing,
      (_, '', _) => BucketKeyProblem.idMissing,
      (_, _, '') => BucketKeyProblem.secretMissing,
      _ when !_bucketFormat.hasMatch(bucket) => BucketKeyProblem.bucketLetters,
      _ when !_idFormat.hasMatch(id) => BucketKeyProblem.idLetters,
      _ when !_secretFormat.hasMatch(secret) => BucketKeyProblem.secretLetters,
      _ => null,
    };
  }

  /// The name of the bucket.
  final String bucket;

  /// The id of the access key, which AWS sees in every request.
  final String id;

  /// The secret access key. It only signs: it goes nowhere.
  final String secret;

  @override
  bool operator ==(Object other) {
    return other is BucketKey &&
        other.bucket == bucket &&
        other.id == id &&
        other.secret == secret;
  }

  @override
  int get hashCode => Object.hash(bucket, id, secret);

  @override
  String toString() => 'BucketKey($bucket)';
}

/// The texts that the person gives to make a [BucketKey].
enum BucketKeyField {
  /// The name of the bucket.
  bucket,

  /// The id of the access key.
  id,

  /// The secret access key.
  secret,
}

/// What keeps three texts from being a [BucketKey].
enum BucketKeyProblem {
  /// There is no name of a bucket.
  bucketMissing(BucketKeyField.bucket, 'falta o bucket'),

  /// There is no id.
  idMissing(BucketKeyField.id, 'falta o id da chave'),

  /// There is no secret.
  secretMissing(BucketKeyField.secret, 'falta a chave secreta'),

  /// The app does not take a bucket with this name.
  bucketLetters(
    BucketKeyField.bucket,
    'nome de bucket só tem letra minúscula, número e hífen',
  ),

  /// The id has something that no id has.
  idLetters(BucketKeyField.id, 'id de chave só tem letra maiúscula e número'),

  /// The secret has something that no secret has.
  secretLetters(
    BucketKeyField.secret,
    'chave secreta só tem letra, número, /, + e =',
  );

  const BucketKeyProblem(this.field, this.text);

  /// Where the person puts it right.
  final BucketKeyField field;

  /// How the app tells it to the person.
  final String text;
}
