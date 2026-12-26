import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Lets the tests of this file talk to a server of theirs, in 127.0.0.1: the
/// tests of Flutter answer 400 to every request.
void useRealNetwork() {
  setUpAll(() {
    final before = HttpOverrides.current;
    HttpOverrides.global = null;
    addTearDown(() => HttpOverrides.global = before);
  });
}
