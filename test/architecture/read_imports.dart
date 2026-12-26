import 'dart:io';

final RegExp _directive = RegExp(
  r'''^\s*(?:import|export)\s*(['"][^;]*);''',
  multiLine: true,
);
final RegExp _address = RegExp(r'''['"]([^'"]+)['"]''');

/// Reads what every Dart file in the `lib/` folder under [root] imports and
/// exports, as it is written there.
///
/// The files are named from [root], with `/`.
Map<String, List<String>> readImports(String root) {
  final files = Directory('$root/lib')
      .listSync(recursive: true)
      .whereType<File>();
  return {
    for (final file in files)
      if (file.path.endsWith('.dart'))
        file.path.substring(root.length + 1).replaceAll(r'\', '/'): _importsIn(
          file.readAsStringSync(),
        ),
  };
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
