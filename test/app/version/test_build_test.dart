import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/version/app_build.dart';

/// Only the tag that publishes a version gives it a number: what is built
/// without one never opens the real data.
void main() {
  test('pubspec.yaml has the version of a build for tests', () {
    expect(File('pubspec.yaml').readAsLinesSync(), contains('version: 0.0.0'));
  });

  // Without a version it would be a build for tests too, and nobody would see
  // that Flutter no longer gives it.
  test('Flutter gives the app the version of pubspec.yaml', () {
    expect(appBuildName, '0.0.0');
  });

  test('what is built without a tag is a build for tests', () {
    expect(AppBuild.named(appBuildName).isTest, isTrue);
  });
}
