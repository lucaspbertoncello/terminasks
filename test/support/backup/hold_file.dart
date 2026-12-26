import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Why a test that holds a file is skipped in this system, or null when it is
/// not: the others change the name of a file that is open.
final String? onlyWindowsHolds = Platform.isWindows
    ? null
    : 'only Windows holds an open file';

/// Holds [file] as another program would, until the result is called or the
/// test ends.
Future<void> Function() holdFile(File file) {
  final held = file.openSync();
  var isHeld = true;
  Future<void> release() async {
    if (isHeld) {
      isHeld = false;
      await held.close();
    }
  }

  addTearDown(release);
  return release;
}

/// Holds [file] as an antivirus does, and lets it go 200 ms later.
void holdForAnInstant(File file) {
  Timer(const Duration(milliseconds: 200), holdFile(file));
}
