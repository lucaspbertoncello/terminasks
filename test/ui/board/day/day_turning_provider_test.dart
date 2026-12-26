import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/board/day/day_turning_provider.dart';

import '../../../support/fakes/fake_turn_motion.dart';

void main() {
  test('the day is turning from the beginning to the end of a turn', () {
    final container = ProviderContainer.test();
    final told = <bool>[];
    container.listen(dayTurningProvider, (_, isTurning) => told.add(isTurning));
    expect(container.read(dayTurningProvider), isFalse);

    container.read(dayTurningProvider.notifier)
      ..begin()
      ..end()
      ..end();

    expect(told, [true, false]);
  });

  test('it has the stage that is on the screen, and tells nobody of it', () {
    final container = ProviderContainer.test();
    final told = <bool>[];
    container.listen(dayTurningProvider, (_, isTurning) => told.add(isTurning));
    final turning = container.read(dayTurningProvider.notifier);
    final (first, second) = (FakeTurnMotion(), FakeTurnMotion());
    expect(turning.motion(), isNull);

    turning.attach(first);
    expect(turning.motion(), same(first));
    turning.attach(second);
    expect(turning.motion(), same(second));

    // The one that leaves is not the one that is there.
    turning.detach(first);
    expect(turning.motion(), same(second));
    turning.detach(second);
    expect(turning.motion(), isNull);
    expect(told, isEmpty);
  });
}
