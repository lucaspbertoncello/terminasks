import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:terminasks/domain/settings/app_font.dart';

// What is loaded stays for the files of tests that run after this one.
final Set<String> _loaded = {};

/// Loads the ten fonts of the app, for the tests that write in more than one.
Future<void> loadAppFonts() async {
  for (final font in AppFont.values) {
    await loadAppFont(font);
  }
}

/// Loads [font] from the files that `pubspec.yaml` declares under its label,
/// so a font that the app does not declare is missing here too.
Future<void> loadAppFont(AppFont font) async {
  if (!_loaded.add(font.label)) {
    return;
  }
  final loader = FontLoader(font.label);
  for (final file in await declaredFiles(font)) {
    loader.addFont(rootBundle.load(file));
  }
  await loader.load();
}

/// The files that the app declares for [font].
///
/// Throws a [StateError] when it declares none.
Future<List<String>> declaredFiles(AppFont font) async {
  final manifest = jsonDecode(await rootBundle.loadString('FontManifest.json'));
  final family = (manifest as List<Object?>)
      .cast<Map<String, Object?>>()
      .singleWhere((family) => family['family'] == font.label);
  return [
    for (final file
        in (family['fonts'] as List<Object?>).cast<Map<String, Object?>>())
      file['asset'] as String,
  ];
}
