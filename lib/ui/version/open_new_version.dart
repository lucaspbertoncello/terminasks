import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/domain/version/installer_system.dart';
import 'package:terminasks/domain/version/new_version_text.dart';
import 'package:terminasks/domain/version/published_version.dart';
import 'package:terminasks/ui/notes/links/link_opener_provider.dart';
import 'package:terminasks/ui/status_bar/failure_notice.dart';
import 'package:terminasks/ui/status_bar/status_message_provider.dart';

/// Opens out of the app the installer of [published] for this system, or the
/// page of the version when there is none. The status bar says when it could
/// not.
Future<void> openNewVersion(WidgetRef ref, PublishedVersion published) async {
  final system = switch (defaultTargetPlatform) {
    TargetPlatform.windows => InstallerSystem.windows,
    TargetPlatform.linux => InstallerSystem.linux,
    TargetPlatform.macOS => InstallerSystem.macos,
    _ => null,
  };
  final isOpen = await ref.read(linkOpenerProvider)(
    published.addressFor(system),
  );
  // The system may answer after the bar left the screen.
  if (!isOpen && ref.context.mounted) {
    ref.read(statusMessageProvider.notifier).showFailure(newVersionNotOpened);
  }
}
