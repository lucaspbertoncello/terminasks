import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'capture_pixels.dart';

/// Writes what is on the screen in `build/portraits/[name].png`, for a person
/// to look at.
Future<void> savePortrait(WidgetTester tester, String name) async {
  final portrait = await capturePng(tester);

  final file = File('build/portraits/$name.png')
    ..createSync(recursive: true)
    ..writeAsBytesSync(portrait);
  expect(file.lengthSync(), greaterThan(0));
}
