import 'package:terminasks/domain/version/app_version.dart';
import 'package:terminasks/domain/version/installer_system.dart';

/// The page of the versions. Nothing outside of it is ever opened.
const String releasesPage =
    'https://github.com/lucaspbertoncello/terminasks/releases/';

/// Where GitHub tells which one is the last.
const String latestVersionAddress =
    'https://api.github.com/repos/lucaspbertoncello/terminasks/releases/latest';

/// The last version published.
final class PublishedVersion {
  const PublishedVersion._({
    required this.version,
    required this.title,
    required this._page,
    required this._installers,
  });

  /// Reads what GitHub answers about a version, or returns null when it is not
  /// a version of the app.
  static PublishedVersion? fromAnswer(Object? json) {
    if (json case {
      'tag_name': final String tag,
      'name': final String? name,
      'html_url': final String page,
      'assets': final List<Object?> assets,
    }) {
      final version = _versionOf(tag);
      final files = _filesOf(assets);
      if (version != null && files != null && _isOfReleases(page)) {
        return PublishedVersion._(
          version: version,
          title: _titleOf(name, version),
          page: page,
          installers: _installersIn(files),
        );
      }
    }
    return null;
  }

  /// The number of the version.
  final AppVersion version;

  /// What it brings, in one line, or null when its name says nothing more than
  /// the number.
  final String? title;

  final String _page;
  final Map<InstallerSystem, String> _installers;

  /// The address of the installer of [system], or the page of the version when
  /// there is none.
  String addressFor(InstallerSystem? system) => _installers[system] ?? _page;

  @override
  bool operator ==(Object other) =>
      other is PublishedVersion &&
      other.version == version &&
      other.title == title &&
      other._page == _page &&
      InstallerSystem.values.every(
        (system) => other._installers[system] == _installers[system],
      );

  @override
  int get hashCode => Object.hash(
    version,
    title,
    _page,
    Object.hashAll(InstallerSystem.values.map((system) => _installers[system])),
  );
}

/// What comes after [releasesPage] in an address of GitHub. With anything else,
/// as a `%2e` or a `\`, a browser may read another place.
final RegExp _plainPath = RegExp(r'^[\w./-]*$');

bool _isOfReleases(String address) {
  if (!address.startsWith(releasesPage)) {
    return false;
  }
  final path = address.substring(releasesPage.length);
  return _plainPath.hasMatch(path) && !path.split('/').contains('..');
}

AppVersion? _versionOf(String tag) {
  return tag.startsWith('v') ? AppVersion.tryParse(tag.substring(1)) : null;
}

String? _titleOf(String? name, AppVersion version) {
  final title = (name ?? '').trim().split(RegExp(r'[\r\n]')).first.trim();
  final saysOnlyTheNumber = title == '$version' || title == 'v$version';
  return title.isEmpty || saysOnlyTheNumber ? null : title;
}

/// The address of each of the [assets], or null when one does not tell it.
List<String>? _filesOf(List<Object?> assets) {
  final files = [
    for (final asset in assets)
      if (asset case {'browser_download_url': final String file}) file,
  ];
  return files.length == assets.length ? files : null;
}

Map<InstallerSystem, String> _installersIn(List<String> files) {
  return {
    for (final file in files.where(_isOfReleases))
      for (final system in InstallerSystem.values)
        if (file.endsWith(system.fileEnding)) system: file,
  };
}
