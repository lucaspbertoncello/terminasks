import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/shared/reading/when_all_arrive.dart';

const AsyncValue<Object?> _here = AsyncData('here');
const AsyncValue<Object?> _missing = AsyncLoading();

AsyncValue<Object?> _failed(String why) => AsyncError(why, StackTrace.empty);

void main() {
  test('it gives what is built once everything came', () {
    final whole = whenAllArrive([_here, _here], () => 7);

    expect(whole, const AsyncData(7));
  });

  for (var place = 0; place < 3; place++) {
    test('a failure in the place $place wins over what came and what did '
        'not', () {
      final readings = [_here, _missing, _here]..[place] = _failed('broken');

      final whole = whenAllArrive(readings, () => fail('built'));

      expect(whole, isA<AsyncError<Never>>());
      expect(whole.error, 'broken');
      expect(whole.stackTrace, StackTrace.empty);
    });
  }

  test('of two failures, the first of the list is told', () {
    final readings = [_here, _failed('first'), _failed('second')];

    expect(whenAllArrive(readings, () => 7).error, 'first');
  });

  for (var place = 0; place < 2; place++) {
    test('it is loading while the one in the place $place is missing', () {
      final readings = [_here, _here]..[place] = _missing;

      final whole = whenAllArrive(readings, () => fail('built'));

      expect(whole, isA<AsyncLoading<Never>>());
    });
  }
}
