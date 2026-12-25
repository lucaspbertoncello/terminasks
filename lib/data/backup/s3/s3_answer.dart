import 'dart:io';

import 'package:terminasks/domain/backup/backup_refusal.dart';
import 'package:terminasks/domain/backup/bucket_failure.dart';

final RegExp _errorCode = RegExp(
  r'<Error>.*?<Code>([\w.-]+)</Code>',
  dotAll: true,
);
final RegExp _wholeList = RegExp(
  '<ListBucketResult.*</ListBucketResult>',
  dotAll: true,
);
final RegExp _key = RegExp('<Key>(.*?)</Key>', dotAll: true);
final RegExp _nextToken = RegExp(
  '<NextContinuationToken>(.*?)</NextContinuationToken>',
  dotAll: true,
);
const String _isTruncated = '<IsTruncated>true</IsTruncated>';

/// The signs that XML writes in another way.
final RegExp _escaped = RegExp('&(amp|lt|gt|quot|apos);');
const Map<String, String> _signs = {
  'amp': '&',
  'lt': '<',
  'gt': '>',
  'quot': '"',
  'apos': "'",
};

/// Answers of S3 that are not about the request: later it may be taken.
const Set<int> _passingStatuses = {
  HttpStatus.internalServerError,
  HttpStatus.serviceUnavailable,
  HttpStatus.temporaryRedirect,
};
const Set<String> _passingCodes = {
  'RequestTimeout',
  'IncompleteBody',
  'OperationAborted',
};

/// The header with the SHA-256 of a copy, in base64, both ways.
const String checksumHeader = 'x-amz-checksum-sha256';

/// One page of the list of what is in a bucket.
typedef S3Page = ({List<String> keys, String? nextToken});

/// What came back from S3, or from who answered in its place.
///
/// It never says its [text].
final class S3Answer {
  /// Creates an answer.
  const S3Answer({
    required this.status,
    this.text = '',
    this.region,
    this.checksum,
  });

  /// The number of the answer in HTTP.
  final int status;

  /// The body, when it was not a copy.
  final String text;

  /// Where the bucket is, when S3 says it.
  final String? region;

  /// The SHA-256 of the copy that came, in base64, when S3 has it.
  final String? checksum;

  /// Whether S3 did what was asked.
  bool get isOk => status == HttpStatus.ok;

  /// What S3 calls the error, or null when this is not an error of S3.
  String? get errorCode => _errorCode.firstMatch(text)?[1];

  /// Whether the request went to a region that is not the one of the bucket.
  bool get isOfAnotherRegion => switch ((status, errorCode)) {
    (HttpStatus.movedPermanently, 'PermanentRedirect') ||
    (HttpStatus.badRequest, 'AuthorizationHeaderMalformed') => true,
    _ => false,
  };

  /// Reads the page of a list. Throws a [BucketUnreachable] when this is
  /// something else.
  S3Page get page {
    final nextToken = _nextToken.firstMatch(text)?[1];
    final isTruncated = text.contains(_isTruncated);
    if (!_wholeList.hasMatch(text) || (isTruncated && nextToken == null)) {
      throw const BucketUnreachable();
    }
    return (
      keys: [
        for (final match in _key.allMatches(text)) _unescaped('${match[1]}'),
      ],
      nextToken: isTruncated && nextToken != null
          ? _unescaped(nextToken)
          : null,
    );
  }

  /// What this answer, which is not [isOk], says of what was asked.
  BucketFailure get failure {
    final code = errorCode;
    if (code == null ||
        _passingStatuses.contains(status) ||
        _passingCodes.contains(code)) {
      return const BucketUnreachable();
    }
    return BucketRefused(switch (code) {
      'NoSuchBucket' => const BackupRefusal(RefusalCause.noBucket),
      'InvalidAccessKeyId' => const BackupRefusal(RefusalCause.unknownKey),
      'SignatureDoesNotMatch' => const BackupRefusal(RefusalCause.wrongSecret),
      'AccessDenied' => const BackupRefusal(RefusalCause.noPermission),
      'RequestTimeTooSkewed' => const BackupRefusal(RefusalCause.wrongClock),
      _ => BackupRefusal(RefusalCause.other, code: code),
    });
  }
}

String _unescaped(String text) {
  return text.replaceAllMapped(_escaped, (match) => '${_signs[match[1]]}');
}
