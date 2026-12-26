import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/data/version/app_build_provider.dart';
import 'package:terminasks/data/version/read_latest_version_provider.dart';
import 'package:terminasks/domain/version/published_version.dart';

/// The version to download, or null when there is none to tell. Only a
/// published build asks.
final FutureProvider<PublishedVersion?> newVersionProvider = FutureProvider((
  ref,
) async {
  final installed = ref.watch(appBuildProvider).version;
  if (installed == null) {
    return null;
  }
  final last = await ref.watch(readLatestVersionProvider)();
  return last == null || last.version.compareTo(installed) <= 0 ? null : last;
});
