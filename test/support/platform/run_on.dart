import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

/// Makes the app believe that it is on [platform], until the test ends. For a
/// plain `test`: one of the screen takes a variant, such as `onWindows`.
void runOn(TargetPlatform platform) {
  debugDefaultTargetPlatformOverride = platform;
  addTearDown(() => debugDefaultTargetPlatformOverride = null);
}
