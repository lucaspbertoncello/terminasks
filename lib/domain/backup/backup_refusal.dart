import 'package:terminasks/domain/backup/bucket_key.dart';

/// What S3 has against a request.
enum RefusalCause {
  /// There is no bucket with this name.
  noBucket,

  /// S3 does not know the id of the key.
  unknownKey,

  /// The secret is not the one of this id.
  wrongSecret,

  /// The key may not do this in the bucket.
  noPermission,

  /// The clock of the computer is too far from the right time.
  wrongClock,

  /// Anything else, which only its code tells.
  other,
}

/// Why S3 said no.
final class BackupRefusal {
  /// Creates the refusal for [cause]. The [code] of S3 comes only with
  /// [RefusalCause.other], and always with it.
  const BackupRefusal(this.cause, {this.code})
    : assert((cause == RefusalCause.other) == (code != null));

  /// What S3 has against the request.
  final RefusalCause cause;

  /// What S3 calls a refusal that has no text of its own.
  final String? code;

  /// How the app tells it to the person.
  String get text => switch (cause) {
    RefusalCause.noBucket => 'esse bucket não existe',
    RefusalCause.unknownKey => 'o S3 não conhece este id de chave',
    RefusalCause.wrongSecret => 'a chave secreta não é a deste id',
    RefusalCause.noPermission => 'a chave não tem permissão nesse bucket',
    RefusalCause.wrongClock => 'o relógio do computador está errado',
    RefusalCause.other => 'o S3 recusou ($code)',
  };

  /// Where the person puts it right, or null when it is in none of the fields.
  BucketKeyField? get field => switch (cause) {
    RefusalCause.noBucket || RefusalCause.noPermission => BucketKeyField.bucket,
    RefusalCause.unknownKey => BucketKeyField.id,
    RefusalCause.wrongSecret => BucketKeyField.secret,
    RefusalCause.wrongClock || RefusalCause.other => null,
  };

  @override
  bool operator ==(Object other) {
    return other is BackupRefusal && other.cause == cause && other.code == code;
  }

  @override
  int get hashCode => Object.hash(cause, code);

  @override
  String toString() {
    return 'BackupRefusal(${cause.name}${code == null ? '' : ', $code'})';
  }
}
