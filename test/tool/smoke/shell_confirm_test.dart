import 'package:flutter_test/flutter_test.dart';

import '../../support/smoke/run_bash.dart';

/// How a script of Linux or Mac ends after [scene], and what it says.
({int code, String said}) _endAfter(String scene) {
  return runBash([
    '-c',
    '''
set -euo pipefail
. tool/smoke/confirm.sh
tell_state() { echo 'the state'; }
clean_up() { echo 'cleaned'; }
watch_the_end
$scene
''',
  ]);
}

void main() {
  test('a script with everything as expected ends with 0, and tells it', () {
    final end = _endAfter('see one; see two; confirm_equal size 3 3');

    expect(end.code, 0, reason: end.said);
    expect(end.said, 'one\ntwo\ncleaned\n::notice::one%0Atwo\n');
  });

  test('a script that saw something else goes on, ends with 1 and tells it '
      'last', () {
    final end = _endAfter('confirm_equal size 3 4; see after');

    expect(end.code, 1);
    expect(end.said, contains('after\n'));
    expect(end.said, contains('the state\ncleaned\n'));
    expect(end.said.trim(), endsWith('size: expected 3, found 4'));
  });

  test('a script that was stopped does nothing else, and tells why', () {
    final end = _endAfter("stop 'no window'; see after");

    expect(end.code, 1);
    expect(end.said, isNot(contains('after')));
    expect(end.said, contains('the state\ncleaned\n'));
    expect(end.said.trim(), endsWith('no window'));
  });

  test('a command that fails stops the script, which tells which one', () {
    final end = _endAfter('look() { ls no-such-file; }; look; see after');

    expect(end.code, isNot(0));
    expect(end.said, isNot(contains('after')));
    expect(
      end.said,
      contains('NOT AS EXPECTED\nstopped at: ls no-such-file\n'),
    );
  });

  test('a script that time ended tells what there was, and where it was', () {
    final end = _endAfter(
      r'look() { kill -TERM $$; see after; }; see one; look',
    );

    expect(end.code, isNot(0));
    expect(end.said, isNot(contains('after')));
    expect(end.said, contains('the state\ncleaned\n'));
    expect(end.said, isNot(contains('::notice::')));
    expect(end.said, contains('stopped at: a signal to end, in look\n'));
  });

  test('a script that fell after something else tells the two', () {
    final end = _endAfter('confirm_equal size 3 4; ls no-such-file');

    expect(end.code, isNot(0));
    expect(
      end.said,
      contains('size: expected 3, found 4\nstopped at: ls no-such-file\n'),
    );
  });

  test('a command that has to work stops the script with what it said', () {
    final end = _endAfter(
      "run 'installing' bash -c 'echo no room; exit 3'; see after",
    );

    expect(end.code, 1);
    expect(end.said, isNot(contains('after')));
    expect(end.said.trim(), endsWith('installing: it failed with\nno room'));
  });

  test('waiting ends when the answer is yes, or when time is up', () {
    final end = _endAfter(
      'wait_until 60 true && see came; wait_until 0 false || see late',
    );

    expect(end.code, 0, reason: end.said);
    expect(end.said, startsWith('came\nlate\n'));
  });
}
