import 'package:terminasks/domain/version/published_version.dart';

import 'sample_answer.dart';

/// The version that [sampleAnswer] tells, read as the app reads it, with an
/// installer for each system.
PublishedVersion publishedSample({
  String tag = 'v1.2.0',
  String? name = 'o mapa de calor do ano',
}) {
  return PublishedVersion.fromAnswer(
    sampleAnswer(
      tag: tag,
      name: name,
      files: [windowsInstaller, linuxInstaller, macosInstaller],
    ),
  )!;
}
