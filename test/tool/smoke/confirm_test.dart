@TestOn('windows')
library;

import 'package:flutter_test/flutter_test.dart';

import '../../support/smoke/run_powershell.dart';

/// How a script ends after [scene], and what it writes.
({int code, String said}) _endAfter(String scene) {
  final done = runPowerShell(
    r'''
Set-StrictMode -Version 2.0
$ErrorActionPreference = 'Stop'
$script:Failures = 0
$script:Seen = @()
. ./tool/smoke/confirm.ps1
'''
    '$scene\nexit (Write-Outcome)',
  );
  expect(done.error, isEmpty);
  return (code: done.code, said: done.said.trim());
}

void main() {
  test('a script with everything as expected ends with 0', () {
    final end = _endAfter(r"$script:Seen += 'one', 'two'");

    expect(end, (code: 0, said: '::notice::one%0Atwo'));
  });

  test('a script that saw something else ends with 1, and tells both', () {
    final end = _endAfter(
      r"$script:Seen += 'one'; Confirm-Equal 'size' '3' '4'",
    );

    expect(end.code, 1);
    expect(end.said, contains('::error::size: expected 3, found 4'));
    expect(end.said, contains('::notice::one'));
  });

  test('a script that was stopped ends with 1, and tells why', () {
    final end = _endAfter(r"try { throw 'no window' } catch { Write-Stop $_ }");

    expect(end.code, 1);
    expect(end.said, startsWith('::error::no window%0A'));
  });
}
