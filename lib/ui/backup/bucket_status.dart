import 'package:flutter/foundation.dart';
import 'package:terminasks/domain/backup/backup_copy.dart';
import 'package:terminasks/domain/backup/backup_refusal.dart';

/// What the app knows about the bucket. It has its name, and never the key.
sealed class BucketStatus {
  const BucketStatus();

  /// Why S3 said no the last time, or null when it did not.
  BackupRefusal? get refusal => null;

  /// What is known while [bucket] is asked again.
  BucketStatus whileAsking(String bucket) => BucketLooking(bucket: bucket);

  /// What is known once [bucket] did not answer.
  BucketStatus withoutAnswer(String bucket) => BucketSilent(bucket: bucket);

  /// What is known once [bucket] said that it has [copies]. What S3 refused
  /// before may be refused again: it stays until what is to go [isAllThere].
  BucketStatus withCopies(
    List<BackupCopy> copies, {
    required String bucket,
    required bool isAllThere,
  }) {
    return BucketListed(
      bucket: bucket,
      copies: copies,
      refusal: isAllThere ? null : refusal,
    );
  }

  /// What is known once S3 refused something of [bucket].
  BucketStatus refusedWith(BackupRefusal refusal, {required String bucket}) {
    return BucketClosed(bucket: bucket, refusal: refusal);
  }
}

/// There is no key: the copies stay in this computer.
final class BucketWithoutKey extends BucketStatus {
  /// Creates the status of an app with no key.
  const BucketWithoutKey();

  @override
  bool operator ==(Object other) => other is BucketWithoutKey;

  @override
  int get hashCode => (BucketWithoutKey).hashCode;

  @override
  String toString() => 'BucketWithoutKey()';
}

/// Nobody answered yet since the app opened.
final class BucketLooking extends BucketStatus {
  /// Creates the status of who waits for the answer of [bucket].
  const BucketLooking({this.bucket});

  /// The name of the bucket, or null while not even the vault answered.
  final String? bucket;

  @override
  bool operator ==(Object other) {
    return other is BucketLooking && other.bucket == bucket;
  }

  @override
  int get hashCode => Object.hash(BucketLooking, bucket);

  @override
  String toString() => 'BucketLooking($bucket)';
}

/// S3 said what there is in the bucket. The list stays, whatever comes after.
final class BucketListed extends BucketStatus {
  /// Creates the status of a [bucket] that has [copies], the newest first.
  BucketListed({
    required this.bucket,
    required List<BackupCopy> copies,
    this.refusal,
  }) : copies = List.unmodifiable(copies);

  /// The name of the bucket.
  final String bucket;

  /// The copies that are there, the newest first.
  final List<BackupCopy> copies;

  /// Why S3 refused what came after the list, or null when it did not.
  @override
  final BackupRefusal? refusal;

  @override
  BucketStatus whileAsking(String bucket) => this;

  @override
  BucketStatus withoutAnswer(String bucket) => this;

  @override
  BucketStatus refusedWith(BackupRefusal refusal, {required String bucket}) {
    return BucketListed(bucket: bucket, copies: copies, refusal: refusal);
  }

  @override
  bool operator ==(Object other) {
    return other is BucketListed &&
        other.bucket == bucket &&
        listEquals(other.copies, copies) &&
        other.refusal == refusal;
  }

  @override
  int get hashCode => Object.hash(bucket, Object.hashAll(copies), refusal);

  @override
  String toString() => 'BucketListed($bucket, $copies, refusal: $refusal)';
}

/// Nobody answers, and there is no list to show.
final class BucketSilent extends BucketStatus {
  /// Creates the status of a [bucket] that does not answer.
  const BucketSilent({required this.bucket});

  /// The name of the bucket.
  final String bucket;

  @override
  bool operator ==(Object other) {
    return other is BucketSilent && other.bucket == bucket;
  }

  @override
  int get hashCode => Object.hash(BucketSilent, bucket);

  @override
  String toString() => 'BucketSilent($bucket)';
}

/// S3 refused before it said what there is in the bucket.
final class BucketClosed extends BucketStatus {
  /// Creates the status of a [bucket] that S3 does not open.
  const BucketClosed({required this.bucket, required this.refusal});

  /// The name of the bucket.
  final String bucket;

  /// Why S3 said no.
  @override
  final BackupRefusal refusal;

  @override
  bool operator ==(Object other) {
    return other is BucketClosed &&
        other.bucket == bucket &&
        other.refusal == refusal;
  }

  @override
  int get hashCode => Object.hash(BucketClosed, bucket, refusal);

  @override
  String toString() => 'BucketClosed($bucket, $refusal)';
}
