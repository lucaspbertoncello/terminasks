import 'dart:io';

import 'package:path/path.dart' as p;

/// The folder of the app, inside the one the system keeps for app data.
const String _folderName = 'terminasks';
const String _fileName = 'terminasks.sqlite';

/// Where the database is, in the folder that each system keeps for app data.
///
/// Takes the values of `Platform.operatingSystem` and `Platform.environment`,
/// and does not touch the disk. Throws a [StateError] when the system does not
/// say where the folder is.
File appDatabaseFile({
  required String operatingSystem,
  required Map<String, String> environment,
}) {
  final paths = operatingSystem == 'windows' ? p.windows : p.posix;
  final dataFolder = switch (operatingSystem) {
    'windows' => _required('APPDATA', environment),
    'linux' => _linuxDataFolder(environment),
    'macos' => paths.join(
      _required('HOME', environment),
      'Library',
      'Application Support',
    ),
    _ => throw UnsupportedError('No data folder for $operatingSystem.'),
  };
  return File(paths.join(dataFolder, _folderName, _fileName));
}

/// Follows the XDG specification, which ignores a path that is not absolute.
String _linuxDataFolder(Map<String, String> environment) {
  final chosen = environment['XDG_DATA_HOME'];
  if (chosen != null && p.posix.isAbsolute(chosen)) {
    return chosen;
  }
  return p.posix.join(_required('HOME', environment), '.local', 'share');
}

String _required(String variable, Map<String, String> environment) {
  final value = environment[variable];
  if (value == null || value.isEmpty) {
    throw StateError('The environment variable $variable is not set.');
  }
  return value;
}
