import 'package:terminasks/domain/version/app_version.dart';

/// Which app this is: a published version, or a build for tests, which never
/// opens the real data.
final class AppBuild {
  /// A build that nobody published.
  const AppBuild.test() : version = null;

  const AppBuild._published(AppVersion this.version);

  /// The build to which the tools gave [name].
  ///
  /// Without a name, or with one that is not the number of a version, it is a
  /// build for tests: a mistake to that side only opens an empty database.
  factory AppBuild.named(String? name) {
    final version = name == null ? null : AppVersion.tryParse(name);
    return version == null || version == _unpublished
        ? const AppBuild.test()
        : AppBuild._published(version);
  }

  /// The version in `pubspec.yaml`, which is never published.
  static const AppVersion _unpublished = AppVersion(0, 0, 0);

  /// The published version, or null in a build for tests.
  final AppVersion? version;

  /// Whether this is a build for tests.
  bool get isTest => version == null;

  /// The name under which this build keeps its data.
  String get dataName => isTest ? 'terminasks-teste' : 'terminasks';

  /// Where this build keeps its copies in the bucket, up to the last `/`.
  String get bucketFolder => isTest ? 'terminasks/teste/' : 'terminasks/';
}
