import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/app/motion/windows_motion_setting.dart';

/// Writes True or False, by another way than the one of the app.
const String _askWindows =
    'Add-Type -AssemblyName PresentationFramework; '
    '[System.Windows.SystemParameters]::ClientAreaAnimation';

void main() {
  test('says the same as Windows about its animations', () {
    final answer = Process.runSync('powershell', [
      '-NoProfile',
      '-Command',
      _askWindows,
    ]);
    final expected = switch ('${answer.stdout}'.trim()) {
      'True' => true,
      'False' => false,
      _ => fail('Windows did not answer: ${answer.stderr}'),
    };

    expect(readWindowsAnimations(), expected);
  }, testOn: 'windows');
}
