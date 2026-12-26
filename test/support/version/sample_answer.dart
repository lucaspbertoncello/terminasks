import 'package:terminasks/domain/version/published_version.dart';

/// The address of the file [name] in the version `v1.2.0`.
String sampleFile(String name) => '${releasesPage}download/v1.2.0/$name';

/// The page of the version `v1.2.0`.
const String samplePage = '${releasesPage}tag/v1.2.0';

/// The installer of each system in the version `v1.2.0`.
final String windowsInstaller = sampleFile(
  'terminasks-1.2.0-windows-x64-setup.exe',
);

/// The installer of Linux.
final String linuxInstaller = sampleFile('terminasks-1.2.0-linux-amd64.deb');

/// The installer of macOS.
final String macosInstaller = sampleFile(
  'terminasks-1.2.0-macos-universal.dmg',
);

/// What GitHub answers about a version, as far as the app reads it, with the
/// files at [files].
Map<String, Object?> sampleAnswer({
  String tag = 'v1.2.0',
  String? name = 'o mapa de calor do ano',
  String page = samplePage,
  List<String>? files,
}) {
  return {
    'tag_name': tag,
    'name': name,
    'html_url': page,
    'draft': false,
    'assets': [
      for (final file in files ?? [windowsInstaller, linuxInstaller])
        {'browser_download_url': file, 'size': 434234},
    ],
  };
}
