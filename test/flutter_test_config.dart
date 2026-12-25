import 'dart:async';
import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// Runs before the tests of every file: without it, the tests draw every letter
/// as a square of the test font.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  final binding = TestWidgetsFlutterBinding.ensureInitialized();
  if (binding is AutomatedTestWidgetsFlutterBinding) {
    // Of ten by default: what waits for something that never comes would hold
    // the others for all of them.
    binding.defaultTestTimeout = const Timeout(Duration(minutes: 2));
  }
  await _loadDeclaredFonts();
  await testMain();
}

/// Loads the fonts under the names that `pubspec.yaml` gives them, so a font
/// that the app does not declare is missing here too.
Future<void> _loadDeclaredFonts() async {
  final manifest = jsonDecode(await rootBundle.loadString('FontManifest.json'));
  for (final family
      in (manifest as List<Object?>).cast<Map<String, Object?>>()) {
    final loader = FontLoader(family['family'] as String);
    for (final font
        in (family['fonts'] as List<Object?>).cast<Map<String, Object?>>()) {
      loader.addFont(rootBundle.load(font['asset'] as String));
    }
    await loader.load();
  }
}
