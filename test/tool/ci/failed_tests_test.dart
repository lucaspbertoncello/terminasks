import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';

import '../../../tool/ci/failed_tests.dart';

void main() {
  test('tells the file, the name and the reason of what failed, and nothing of '
      'what passed', () {
    final lines = [
      _suite(0, r'D:\a\terminasks\test\domain\day_test.dart'),
      _start(1, 'a day has a code'),
      _start(2, 'a day has a week'),
      _told(1, {'type': 'print', 'message': 'nothing wrong here'}),
      _told(2, {'type': 'error', 'error': 'Expected: <1>\n  Actual: <2>\n'}),
      _done(1, 'success'),
      _done(2, 'failure'),
    ];

    expect(failedTests(lines), [
      '[domain/day_test.dart] a day has a week\n'
          '   Expected: <1> Actual: <2>',
    ]);
  });

  test('of a widget test, tells only what it threw, with short colors', () {
    const report =
        '══╡ EXCEPTION CAUGHT BY FLUTTER TEST FRAMEWORK ╞══\n'
        'The following TestFailure was thrown running a test:\n'
        'Expected: Color:<Color(alpha: 1.0000, red: 0.1216, green: 0.1176, '
        'blue: 0.1137, colorSpace: ColorSpace.sRGB)>\n'
        '  Actual: <null>\n'
        '\n'
        'When the exception was thrown, this was the stack:\n'
        '#4 main.<anonymous closure>\n';
    final lines = [
      _suite(0, '/home/runner/terminasks/test/ui/card_test.dart'),
      _start(1, 'the card has a ground'),
      _told(1, {'type': 'print', 'message': report}),
      _told(1, {'type': 'error', 'error': 'Test failed. See exception logs.'}),
      _done(1, 'error'),
    ];

    expect(failedTests(lines), [
      '[ui/card_test.dart] the card has a ground\n'
          '   Expected: Color:<#1F1E1D> Actual: <null>',
    ]);
  });

  test('of files joined in a program, tells the one that the name has', () {
    final lines = [
      _suite(
        0,
        '/Users/runner/terminasks/build/joined_tests/program_0_test.dart',
      ),
      _start(1, '[ui/card_test.dart] the card has a ground'),
      _told(1, {'type': 'error', 'error': 'Expected: <1>'}),
      _done(1, 'failure'),
    ];

    expect(failedTests(lines), [
      '[ui/card_test.dart] the card has a ground\n   Expected: <1>',
    ]);
  });

  test('goes over the lines that are not of the tests', () {
    final lines = ['', 'Downloading…', '[{"event":"test.startedProcess"}]'];

    expect(failedTests(lines), isEmpty);
  });
}

String _suite(int id, String path) {
  return jsonEncode({
    'type': 'suite',
    'suite': {'id': id, 'platform': 'vm', 'path': path},
  });
}

String _start(int id, String name) {
  return jsonEncode({
    'type': 'testStart',
    'test': {'id': id, 'name': name, 'suiteID': 0},
  });
}

String _told(int id, Map<String, String> what) {
  return jsonEncode({'testID': id, ...what});
}

String _done(int id, String result) {
  return jsonEncode({'type': 'testDone', 'testID': id, 'result': result});
}
