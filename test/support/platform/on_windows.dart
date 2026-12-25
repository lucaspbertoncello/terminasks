import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

/// Runs a test as if the app were on Windows. A test runs as on Android, where
/// text fields and scrollbars behave in another way.
final TargetPlatformVariant onWindows = TargetPlatformVariant.only(
  TargetPlatform.windows,
);
