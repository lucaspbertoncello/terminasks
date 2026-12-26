import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/domain/version/app_build.dart';

/// Which app this is: a build for tests, until the startup gives the real one.
final Provider<AppBuild> appBuildProvider = Provider(
  (ref) => const AppBuild.test(),
);
