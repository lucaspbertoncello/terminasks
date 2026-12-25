import 'package:flutter/painting.dart';

/// Runs [body], from the first frame on, with the shadows of the real app. In
/// tests, Flutter draws them with no blur.
Future<void> withShadows(Future<void> Function() body) async {
  debugDisableShadows = false;
  try {
    await body();
  } finally {
    // The test framework checks it before any tear down.
    debugDisableShadows = true;
  }
}
