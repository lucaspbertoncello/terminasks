import 'package:flutter_test/flutter_test.dart';

import 'notes_exceptions.dart';

void main() {
  const exceptions = {'heading': 'width is 54.00, not 36.00'};

  test('what an exception says is left out, with the row of its letters', () {
    expect(
      unexplainedDifferences([
        'heading: width is 54.00, not 36.00; letters stand on row 70, not 82',
      ], exceptions),
      isEmpty,
    );
  });

  test('anything else in the same part is not', () {
    const more = 'heading: width is 54.00, not 36.00; size is 13.0, not 15.0';

    expect(unexplainedDifferences([more], exceptions), [
      more,
      'no longer so: heading: width is 54.00, not 36.00',
    ]);
  });

  test('another part is not', () {
    const other = 'close: letters stand on row 70, not 82';

    expect(unexplainedDifferences([other], const {}), [other]);
  });

  test('an exception that is as today now has to go', () {
    expect(unexplainedDifferences(const [], exceptions), hasLength(1));
  });

  test('the mark of a folder in the list may stand on no row', () {
    expect(
      unexplainedDifferences([
        'folders/option:0/box: letters stand on row none, not 158',
      ], const {}),
      isEmpty,
    );
  });
}
