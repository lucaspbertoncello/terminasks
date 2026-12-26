import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/app_font.dart';

import 'support/fonts/load_app_fonts.dart';

/// Runs before the tests of every file: without it, the tests draw every letter
/// as a square of the test font.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  final binding = TestWidgetsFlutterBinding.ensureInitialized();
  if (binding is AutomatedTestWidgetsFlutterBinding) {
    // Of ten by default: what waits for something that never comes would hold
    // the others for all of them.
    binding.defaultTestTimeout = const Timeout(Duration(minutes: 2));
  }
  // Who writes in the other fonts asks for them, with `loadAppFonts`.
  await loadAppFont(AppFont.geist);
  await testMain();
}
