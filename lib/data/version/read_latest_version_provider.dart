import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/domain/version/published_version.dart';

/// Asks for the last version published. Null when there is none to tell.
typedef ReadLatestVersion = Future<PublishedVersion?> Function();

/// How the app asks for the last version published.
///
/// It answers that there is none until the startup gives the real one.
final Provider<ReadLatestVersion> readLatestVersionProvider = Provider(
  (ref) =>
      () async => null,
);
