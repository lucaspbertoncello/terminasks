import 'package:terminasks/domain/backup/bucket_key.dart';

/// The key of the examples that AWS publishes. It opens nothing, and it is the
/// only one that a test may have.
const BucketKey exampleKey = BucketKey(
  bucket: 'examplebucket',
  id: 'AKIAIOSFODNN7EXAMPLE',
  secret: 'wJalrXUtnFEMI/K7MDENG/bPxRfiCYEXAMPLEKEY',
);

/// The same one, for another bucket.
final BucketKey otherKey = BucketKey(
  bucket: 'otherbucket',
  id: exampleKey.id,
  secret: exampleKey.secret,
);
