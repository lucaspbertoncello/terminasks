import 'dart:io';

const String _self = 'package:terminasks/';

/// The only file that may talk to the window library.
const String _windowFile = 'lib/app/window/window_manager_app_window.dart';

/// The only file that may hand an address to the system.
const String _linksFile = 'lib/app/links/open_with_system.dart';

/// The only files that may talk to the functions of Windows.
final RegExp _windowsFile = RegExp(r'^lib/app/(?:.+/)?windows_[^/]+\.dart$');

/// What no file may import: the two looks the app does not use, each in its old
/// and in its new address.
const List<String> _forbiddenEverywhere = [
  'package:flutter/material.dart',
  'package:flutter/cupertino.dart',
  'package:material_ui/',
  'package:cupertino_ui/',
];

/// What each layer may not import, by how the address starts.
const Map<String, List<String>> _forbiddenByLayer = {
  'lib/domain/': [
    'package:flutter',
    'package:drift',
    'package:sqlite3',
    'package:riverpod',
    'dart:ui',
    'dart:io',
    'dart:ffi',
    '${_self}data/',
    '${_self}ui/',
    '${_self}app/',
  ],
  'lib/data/': ['${_self}ui/', '${_self}app/', 'package:flutter/'],
  'lib/ui/': [
    '${_self}app/',
    '${_self}data/database/',
    'package:drift',
    'package:sqlite3',
    'dart:io',
    'dart:ffi',
  ],
};

final RegExp _directive = RegExp(
  r'''^\s*(?:import|export)\s*(['"][^;]*);''',
  multiLine: true,
);
final RegExp _address = RegExp(r'''['"]([^'"]+)['"]''');

/// Lists the [imports] that the file at [path] is not allowed to have.
///
/// The [path] starts at the root of the project and uses `/`. Each entry names
/// the file, the import and the reason.
List<String> importViolations(String path, List<String> imports) {
  return [
    for (final import in imports)
      if (_reasonAgainst(path, import) case final reason?)
        '$path imports $import: $reason',
  ];
}

/// Lists the violations of every Dart file in the `lib/` folder under [root].
List<String> violationsInProject(String root) {
  final files = Directory('$root/lib')
      .listSync(recursive: true)
      .whereType<File>();
  return [
    for (final file in files)
      if (file.path.endsWith('.dart'))
        ...importViolations(
          file.path.substring(root.length + 1).replaceAll(r'\', '/'),
          _importsIn(file.readAsStringSync()),
        ),
  ];
}

/// Every address in the import and export directives of [source], including the
/// alternatives of a conditional import.
List<String> _importsIn(String source) {
  return [
    for (final directive in _directive.allMatches(source))
      for (final address in _address.allMatches(directive[1] ?? ''))
        ?address[1],
  ];
}

/// Why [path] may not import [import], or null when it may.
String? _reasonAgainst(String path, String import) {
  if (!import.startsWith('package:') && !import.startsWith('dart:')) {
    return 'an internal import starts with $_self';
  }
  if (_forbiddenEverywhere.any(import.startsWith)) {
    return 'the app does not use Material or Cupertino';
  }
  if (import.startsWith('package:window_manager') && path != _windowFile) {
    return 'only $_windowFile talks to the window';
  }
  if (import.startsWith('package:url_launcher') && path != _linksFile) {
    return 'only $_linksFile hands an address to the system';
  }
  if (import.startsWith('package:win32/') && !_windowsFile.hasMatch(path)) {
    return 'only the windows_*.dart files of lib/app/ talk to Windows';
  }
  for (final MapEntry(key: layer, value: forbidden)
      in _forbiddenByLayer.entries) {
    if (path.startsWith(layer) && forbidden.any(import.startsWith)) {
      return '$layer may not depend on it';
    }
  }
  if (path.startsWith('lib/ui/') &&
      import.startsWith('${_self}data/') &&
      !import.endsWith('_provider.dart')) {
    return 'the screen reaches the data only through providers';
  }
  return null;
}
